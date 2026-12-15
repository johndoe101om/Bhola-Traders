// lib/core/sync/sync_engine.dart
//
// Background sync engine that:
//   1. Watches connectivity changes
//   2. Auto-pushes queued items when network comes back
//   3. Pulls server changes for multi-device support
//   4. Retries failed items with backoff
//   5. Reports sync status to UI via streams

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/repositories/app_repository.dart';

enum SyncStatus {
  idle,
  syncing,
  success,
  failed,
  offline,
}

class SyncState {
  final SyncStatus status;
  final int pendingCount;
  final DateTime? lastSyncAt;
  final String? lastError;
  final int pushedCount;
  final int pulledCount;

  const SyncState({
    this.status = SyncStatus.idle,
    this.pendingCount = 0,
    this.lastSyncAt,
    this.lastError,
    this.pushedCount = 0,
    this.pulledCount = 0,
  });

  static const _sentinel = Object();

  SyncState copyWith({
    SyncStatus? status,
    int? pendingCount,
    DateTime? lastSyncAt,
    Object? lastError = _sentinel,
    int? pushedCount,
    int? pulledCount,
  }) =>
      SyncState(
        status: status ?? this.status,
        pendingCount: pendingCount ?? this.pendingCount,
        lastSyncAt: lastSyncAt ?? this.lastSyncAt,
        lastError:
            lastError == _sentinel ? this.lastError : lastError as String?,
        pushedCount: pushedCount ?? this.pushedCount,
        pulledCount: pulledCount ?? this.pulledCount,
      );

  bool get isOnline => status != SyncStatus.offline;
  bool get isBusy => status == SyncStatus.syncing;
}

class SyncEngine extends ChangeNotifier {
  final AppRepository _repo;

  SyncState _state = const SyncState();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  StreamSubscription<int>? _pendingSub;
  Timer? _periodicTimer;
  Timer? _retryTimer;
  Timer? _debounceTimer;
  bool _disposed = false;
  int _lastKnownPendingCount = 0;

  // Sync intervals
  static const _periodicInterval = Duration(minutes: 5);
  static const _retryInterval = Duration(seconds: 30);
  static const _minSyncInterval = Duration(seconds: 10);

  DateTime? _lastSyncAttempt;

  SyncState get state => _state;
  bool get isOnline => _state.isOnline;

  SyncEngine({required AppRepository repo}) : _repo = repo {
    _init();
  }

  // ── INITIALIZATION ─────────────────────────────────────────────
  void _init() {
    _connectivitySub =
        Connectivity().onConnectivityChanged.listen(_onConnectivityChanged);

    _pendingSub = _repo.watchPendingSyncCount().listen((count) {
      final countIncreased = count > _lastKnownPendingCount;
      _lastKnownPendingCount = count;

      // Clear failed status automatically if queue was emptied (e.g. cleared in Settings)
      final nextStatus = (count == 0 &&
              _state.status == SyncStatus.failed &&
              _state.lastError != null)
          ? SyncStatus.idle
          : _state.status;

      _updateState(_state.copyWith(pendingCount: count, status: nextStatus));

      if (count > 0 &&
          isOnline &&
          !_state.isBusy &&
          (_state.status != SyncStatus.failed || countIncreased)) {
        _debounceTimer?.cancel();
        _debounceTimer = Timer(const Duration(seconds: 4), () {
          if (!_disposed && isOnline && !_state.isBusy) {
            syncNow();
          }
        });
      }
    });

    _initStartupSync();

    _periodicTimer = Timer.periodic(_periodicInterval, (_) => _syncIfDue());

    _loadLastSyncTime();
  }

  Future<void> _initStartupSync() async {
    await _checkConnectivity();
    if (!_disposed && isOnline && !_state.isBusy) {
      await syncNow(force: true);
    }
  }

  Future<void> _loadLastSyncTime() async {
    final prefs = await SharedPreferences.getInstance();
    final ts = prefs.getString('last_sync_at');
    if (ts != null) {
      _updateState(_state.copyWith(lastSyncAt: DateTime.tryParse(ts)));
    }
  }

  Future<void> _saveLastSyncTime(DateTime time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_sync_at', time.toIso8601String());
  }

  // ── CONNECTIVITY ───────────────────────────────────────────────
  Future<void> _checkConnectivity() async {
    try {
      final results = await Connectivity().checkConnectivity();
      final hasNet = results.any((r) => r != ConnectivityResult.none);
      _handleConnectivity(hasNet
          ? results.firstWhere((r) => r != ConnectivityResult.none)
          : ConnectivityResult.none);
    } catch (e) {
      debugPrint('[SyncEngine] Connectivity check failed: $e');
      _handleConnectivity(ConnectivityResult.none);
    }
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final hasNet = results.any((r) => r != ConnectivityResult.none);
    _handleConnectivity(hasNet
        ? results.firstWhere((r) => r != ConnectivityResult.none)
        : ConnectivityResult.none);
  }

  void _handleConnectivity(ConnectivityResult result) {
    final wasOffline = _state.status == SyncStatus.offline;
    final isNowOnline = result != ConnectivityResult.none;

    if (!isNowOnline) {
      _updateState(_state.copyWith(status: SyncStatus.offline));
      return;
    }

    if (wasOffline && isNowOnline) {
      debugPrint('[SyncEngine] Network restored — syncing now');
      syncNow(force: true);
    } else if (_state.status == SyncStatus.offline) {
      _updateState(_state.copyWith(status: SyncStatus.idle));
    }
  }

  // ── SYNC NOW (public) ──────────────────────────────────────────
  Future<SyncResult> syncNow({bool force = false}) async {
    if (_state.isBusy) {
      return SyncResult(success: false, message: 'Already syncing');
    }

    await _checkConnectivity();
    if (!isOnline) {
      return SyncResult(
        success: false,
        message: 'ऑफ़लाइन — इंटरनेट कनेक्शन नहीं है / Offline',
      );
    }

    if (!force && _lastSyncAttempt != null) {
      final elapsed = DateTime.now().difference(_lastSyncAttempt!);
      if (elapsed < _minSyncInterval) {
        return SyncResult(success: true, message: 'Synced recently');
      }
    }

    _lastSyncAttempt = DateTime.now();
    _updateState(_state.copyWith(status: SyncStatus.syncing));

    try {
      final result = await _repo.syncNow(force: force);
      final latestPending = await _repo.watchPendingSyncCount().first;

      if (result.success && latestPending == 0) {
        final now = DateTime.now();
        await _saveLastSyncTime(now);
        _updateState(_state.copyWith(
          status: SyncStatus.success,
          pendingCount: latestPending,
          lastSyncAt: now,
          pushedCount: result.pushed,
          pulledCount: result.pulled,
          lastError: null,
        ));
        debugPrint('[SyncEngine] Synced ↑${result.pushed} ↓${result.pulled}');
        return result;
      } else {
        final errorMsg = result.message ??
            (latestPending > 0
                ? '$latestPending entries pending sync'
                : 'Sync failed');
        _updateState(_state.copyWith(
          status: SyncStatus.failed,
          pendingCount: latestPending,
          pushedCount: result.pushed,
          pulledCount: result.pulled,
          lastError: errorMsg,
        ));
        _scheduleRetry();
        return SyncResult(
          success: false,
          pushed: result.pushed,
          pulled: result.pulled,
          message: errorMsg,
        );
      }
    } catch (e) {
      _updateState(_state.copyWith(
        status: SyncStatus.failed,
        lastError: e.toString(),
      ));
      _scheduleRetry();
      return SyncResult(success: false, message: e.toString());
    }
  }

  // ── PERIODIC SYNC ──────────────────────────────────────────────
  Future<void> _syncIfDue() async {
    if (_state.isBusy) return;
    try {
      await _checkConnectivity();
      if (!isOnline) {
        debugPrint('[SyncEngine] Periodic check: offline, skipping.');
        return;
      }
      debugPrint('[SyncEngine] Periodic 5-minute sync running...');
      await syncNow(force: true);
    } catch (e) {
      debugPrint('[SyncEngine] Periodic sync error: $e');
    }
  }

  // ── RETRY FAILED ───────────────────────────────────────────────
  void _scheduleRetry() {
    _retryTimer?.cancel();
    _retryTimer = Timer(_retryInterval, () {
      if (!_disposed && _state.status == SyncStatus.failed && isOnline) {
        debugPrint('[SyncEngine] Retrying failed sync...');
        syncNow(force: true);
      }
    });
  }

  // ── STATUS UPDATE ──────────────────────────────────────────────
  void _updateState(SyncState newState) {
    if (_disposed) return;
    _state = newState;
    notifyListeners();
  }

  // ── STATUS TEXT ────────────────────────────────────────────────
  String get statusText => switch (_state.status) {
        SyncStatus.idle => _state.lastSyncAt != null
            ? 'Last sync: ${_formatTime(_state.lastSyncAt!)}'
            : 'Not synced yet',
        SyncStatus.syncing => 'Syncing...',
        SyncStatus.success => 'Synced ✓',
        SyncStatus.failed => 'Sync failed — will retry',
        SyncStatus.offline => '📵 Offline — saving locally',
      };

  String get statusTextHindi => switch (_state.status) {
        SyncStatus.idle => 'तैयार है',
        SyncStatus.syncing => 'Sync हो रहा है...',
        SyncStatus.success => 'Sync हो गया ✓',
        SyncStatus.failed => 'Sync नहीं हुआ',
        SyncStatus.offline => '📵 ऑफलाइन — डेटा सेव है',
      };

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _connectivitySub?.cancel();
    _pendingSub?.cancel();
    _periodicTimer?.cancel();
    _retryTimer?.cancel();
    _debounceTimer?.cancel();
    super.dispose();
  }
}
