// lib/data/remote/supabase_sync_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../local/local_database.dart';

class SyncQueueProcessResult {
  final Set<int> acceptedQueueIds;
  final Set<String> acceptedEntityIds;
  final Map<int, String> failedErrors;
  final Set<int> fkFailedQueueIds;
  final String? firstError;

  const SyncQueueProcessResult({
    this.acceptedQueueIds = const {},
    this.acceptedEntityIds = const {},
    this.failedErrors = const {},
    this.fkFailedQueueIds = const {},
    this.firstError,
  });

  bool get hasFailures => failedErrors.isNotEmpty;
}

class PullChangesResult {
  final Map<String, List<Map<String, dynamic>>> data;
  final Map<String, String> tableErrors;
  final String? maxServerUpdatedAt;

  const PullChangesResult({
    required this.data,
    this.tableErrors = const {},
    this.maxServerUpdatedAt,
  });

  static const _coreTables = {
    'client',
    'parties',
    'transactions',
    'bag_movements',
    'employees',
    'attendances',
    'employee_payments',
  };

  bool get hasCriticalErrors =>
      tableErrors.keys.any((k) => _coreTables.contains(k));
}

class _LastPushError {
  final String message;
  final bool isFkViolation;
  final bool isSchemaMismatch;

  const _LastPushError({
    required this.message,
    this.isFkViolation = false,
    this.isSchemaMismatch = false,
  });
}

class SupabaseSyncService {
  final SupabaseClient? _injectedClient;
  _LastPushError? _lastPushError;

  SupabaseSyncService([SupabaseClient? client]) : _injectedClient = client;

  SupabaseClient? get _client => _injectedClient ?? _safeGetClient();

  static SupabaseClient? _safeGetClient() {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  bool get isSupabaseConfigured => _client != null;

  String? get lastPushErrorMessage => _lastPushError?.message;

  void _recordError(String tag, Object error) {
    String msg = error.toString();
    bool isFk = false;
    bool isSchema = false;

    if (error is PostgrestException) {
      final code = error.code ?? '';
      isFk = code == '23503';
      isSchema = code == 'PGRST204' || code == 'PGRST205';
      if (code == 'PGRST205') {
        msg = 'Supabase table missing — run migration SQL';
      } else if (code == 'PGRST204') {
        msg = 'Supabase schema outdated — run migration SQL (${error.message})';
      } else if (code == '23503') {
        msg = 'Referenced parent record not synced yet';
      } else if (code == '23514') {
        msg = 'Invalid value rejected by server constraint';
      } else if (error.message.isNotEmpty) {
        msg = error.message;
      }
    }

    _lastPushError = _LastPushError(
      message: msg,
      isFkViolation: isFk,
      isSchemaMismatch: isSchema,
    );
    debugPrint('[SupabaseSync] $tag error: $error');
  }

  // ── PUSH LOGIC ───────────────────────────────────────────────────

  Future<bool> pushParty(Map<String, dynamic> data) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      debugPrint('[SupabaseSync] pushParty skipped: client not configured');
      return false;
    }
    try {
      await client.from('parties').upsert(_mapToSnakeCase(data));
      return true;
    } catch (e) {
      _recordError('pushParty', e);
      return false;
    }
  }

  Future<bool> deleteParty(String id) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      return false;
    }
    try {
      await client.from('parties').update({
        'is_active': false,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', id);
      return true;
    } catch (e) {
      _recordError('deleteParty', e);
      return false;
    }
  }

  Future<bool> pushTransaction(Map<String, dynamic> data) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      debugPrint(
          '[SupabaseSync] pushTransaction skipped: client not configured');
      return false;
    }
    try {
      final mapped = _sanitizeUuidFields(_mapToSnakeCase(data));
      await client.from('transactions').upsert(mapped);
      return true;
    } catch (e) {
      _recordError('pushTransaction', e);
      return false;
    }
  }

  Future<bool> pushBagMovement(Map<String, dynamic> data) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      debugPrint(
          '[SupabaseSync] pushBagMovement skipped: client not configured');
      return false;
    }
    try {
      final mapped = _sanitizeUuidFields(_mapToSnakeCase(data));
      await client.from('bag_movements').upsert(mapped);
      return true;
    } catch (e) {
      _recordError('pushBagMovement', e);
      return false;
    }
  }

  Future<bool> deleteTransaction(String id) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      return false;
    }
    try {
      await client.from('transactions').update({
        'is_deleted': true,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', id);
      return true;
    } catch (e) {
      _recordError('deleteTransaction', e);
      return false;
    }
  }

  /// Soft-delete bag movement on server so other devices detect the deletion
  /// during pull sync (mirrors the transaction soft-delete pattern).
  Future<bool> deleteBagMovement(String id) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      return false;
    }
    try {
      await client.from('bag_movements').update({
        'is_deleted': true,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', id);
      return true;
    } catch (e) {
      _recordError('deleteBagMovement', e);
      return false;
    }
  }

  Future<bool> pushEmployee(Map<String, dynamic> data) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      debugPrint('[SupabaseSync] pushEmployee skipped: client not configured');
      return false;
    }
    final payload = _mapToSnakeCase(data);
    try {
      await client.from('employees').upsert(payload);
      return true;
    } on PostgrestException catch (e) {
      // Gracefully handle servers where the new exit columns haven't been migrated yet
      if (e.code == 'PGRST204') {
        try {
          final fallback = Map<String, dynamic>.from(payload)
            ..remove('left_date')
            ..remove('leave_reason')
            ..remove('is_deleted');
          await client.from('employees').upsert(fallback);
          return true;
        } catch (fallbackErr) {
          _recordError('pushEmployee(fallback)', fallbackErr);
          return false;
        }
      }
      _recordError('pushEmployee', e);
      return false;
    } catch (e) {
      _recordError('pushEmployee', e);
      return false;
    }
  }

  Future<bool> deleteEmployee(String id) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      return false;
    }
    final now = DateTime.now().toUtc().toIso8601String();
    try {
      await client.from('employees').update({
        'is_active': false,
        'is_deleted': true,
        'updated_at': now,
      }).eq('id', id);
      return true;
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST204') {
        try {
          await client.from('employees').update({
            'is_active': false,
            'updated_at': now,
          }).eq('id', id);
          return true;
        } catch (fallbackErr) {
          _recordError('deleteEmployee(fallback)', fallbackErr);
          return false;
        }
      }
      _recordError('deleteEmployee', e);
      return false;
    } catch (e) {
      _recordError('deleteEmployee', e);
      return false;
    }
  }

  Future<bool> pushAttendance(Map<String, dynamic> data) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      debugPrint(
          '[SupabaseSync] pushAttendance skipped: client not configured');
      return false;
    }
    try {
      await client.from('attendances').upsert(
            _mapToSnakeCase(data),
            onConflict: 'employee_id,attendance_date',
          );
      return true;
    } catch (e) {
      _recordError('pushAttendance', e);
      return false;
    }
  }

  Future<bool> pushEmployeePayment(Map<String, dynamic> data) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      debugPrint(
          '[SupabaseSync] pushEmployeePayment skipped: client not configured');
      return false;
    }
    try {
      await client.from('employee_payments').upsert(_mapToSnakeCase(data));
      return true;
    } catch (e) {
      _recordError('pushEmployeePayment', e);
      return false;
    }
  }

  Future<bool> deleteEmployeePayment(String id) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      return false;
    }
    try {
      await client.from('employee_payments').delete().eq('id', id);
      return true;
    } catch (e) {
      _recordError('deleteEmployeePayment', e);
      return false;
    }
  }

  Future<bool> deleteAttendance(String id) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      return false;
    }
    try {
      await client.from('attendances').delete().eq('id', id);
      return true;
    } catch (e) {
      _recordError('deleteAttendance', e);
      return false;
    }
  }

  Future<bool> pushBeneficiary(Map<String, dynamic> data) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      debugPrint(
          '[SupabaseSync] pushBeneficiary skipped: client not configured');
      return false;
    }
    try {
      final mapped = _sanitizeUuidFields(_mapToSnakeCase(data));
      await client.from('beneficiaries').upsert(mapped);
      return true;
    } catch (e) {
      _recordError('pushBeneficiary', e);
      return false;
    }
  }

  Future<bool> deleteBeneficiary(String id) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      return false;
    }
    try {
      await client.from('beneficiaries').update({
        'is_active': false,
        'is_deleted': true,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', id);
      return true;
    } catch (e) {
      _recordError('deleteBeneficiary', e);
      return false;
    }
  }

  Future<bool> pushContact(Map<String, dynamic> data) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      debugPrint('[SupabaseSync] pushContact skipped: client not configured');
      return false;
    }
    try {
      final mapped = _sanitizeUuidFields(_mapToSnakeCase(data));
      await client.from('contacts').upsert(mapped);
      return true;
    } catch (e) {
      _recordError('pushContact', e);
      return false;
    }
  }

  Future<bool> deleteContact(String id) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      return false;
    }
    try {
      await client.from('contacts').update({
        'is_active': false,
        'is_deleted': true,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', id);
      return true;
    } catch (e) {
      _recordError('deleteContact', e);
      return false;
    }
  }

  Future<bool> pushBankPayment(Map<String, dynamic> data) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      debugPrint(
          '[SupabaseSync] pushBankPayment skipped: client not configured');
      return false;
    }
    try {
      final cleaned = Map<String, dynamic>.from(data)
        ..remove('screenshotPath')
        ..remove('screenshot_path');
      final mapped = _sanitizeUuidFields(_mapToSnakeCase(cleaned));
      final pt = mapped['payment_time'];
      if (pt is String && pt.length > 8) {
        mapped['payment_time'] = pt.substring(0, 8);
      }
      await client.from('bank_payments').upsert(mapped);
      return true;
    } catch (e) {
      _recordError('pushBankPayment', e);
      return false;
    }
  }

  Future<bool> deleteBankPayment(String id) async {
    _lastPushError = null;
    final client = _client;
    if (client == null) {
      _lastPushError =
          const _LastPushError(message: 'Supabase client not configured');
      return false;
    }
    try {
      await client.from('bank_payments').update({
        'is_deleted': true,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', id);
      return true;
    } catch (e) {
      _recordError('deleteBankPayment', e);
      return false;
    }
  }

  // ── PROCESS QUEUE ────────────────────────────────────────────────

  Future<bool> _dispatchQueueItem(
    SyncQueueTableData item,
    Map<String, dynamic> payload,
  ) {
    switch (item.entityType) {
      case 'party':
        return item.operation == 'delete'
            ? deleteParty(item.entityId)
            : pushParty(payload);
      case 'transaction':
        return item.operation == 'delete'
            ? deleteTransaction(item.entityId)
            : pushTransaction(payload);
      case 'bag_movement':
        return item.operation == 'delete'
            ? deleteBagMovement(item.entityId)
            : pushBagMovement(payload);
      case 'employee':
        return item.operation == 'delete'
            ? deleteEmployee(item.entityId)
            : pushEmployee(payload);
      case 'attendance':
        return item.operation == 'delete'
            ? deleteAttendance(item.entityId)
            : pushAttendance(payload);
      case 'employee_payment':
        return item.operation == 'delete'
            ? deleteEmployeePayment(item.entityId)
            : pushEmployeePayment(payload);
      case 'beneficiary':
        return item.operation == 'delete'
            ? deleteBeneficiary(item.entityId)
            : pushBeneficiary(payload);
      case 'contact':
        return item.operation == 'delete'
            ? deleteContact(item.entityId)
            : pushContact(payload);
      case 'bank_payment':
        return item.operation == 'delete'
            ? deleteBankPayment(item.entityId)
            : pushBankPayment(payload);
      default:
        _lastPushError =
            _LastPushError(message: 'Unknown entity type: ${item.entityType}');
        return Future.value(false);
    }
  }

  Future<SyncQueueProcessResult> processSyncQueueDetailed(
      List<SyncQueueTableData> items) async {
    final acceptedQueueIds = <int>{};
    final acceptedEntityIds = <String>{};
    final failedErrors = <int, String>{};
    final fkFailedQueueIds = <int>{};
    String? firstError;

    for (final item in items) {
      _lastPushError = null;
      bool success = false;
      try {
        final decoded = jsonDecode(item.payload);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Sync payload must be a JSON object');
        }
        success = await _dispatchQueueItem(item, decoded);
      } catch (e) {
        _lastPushError = _LastPushError(message: e.toString());
        success = false;
      }

      if (success) {
        acceptedQueueIds.add(item.id);
        acceptedEntityIds.add(item.entityId);
      } else {
        final errMsg = _lastPushError?.message ?? 'Sync failed';
        failedErrors[item.id] = errMsg;
        firstError ??= errMsg;
        if (_lastPushError?.isFkViolation == true) {
          fkFailedQueueIds.add(item.id);
        }
      }
    }

    return SyncQueueProcessResult(
      acceptedQueueIds: acceptedQueueIds,
      acceptedEntityIds: acceptedEntityIds,
      failedErrors: failedErrors,
      fkFailedQueueIds: fkFailedQueueIds,
      firstError: firstError,
    );
  }

  Future<List<String>> processSyncQueue(List<SyncQueueTableData> items) async {
    final res = await processSyncQueueDetailed(items);
    return res.acceptedEntityIds.toList();
  }

  // ── PULL LOGIC ───────────────────────────────────────────────────

  Future<PullChangesResult> pullChangesDetailed(
      String? lastSyncTimestamp) async {
    final Map<String, List<Map<String, dynamic>>> results = {
      'parties': [],
      'transactions': [],
      'bag_movements': [],
      'employees': [],
      'attendances': [],
      'employee_payments': [],
      'beneficiaries': [],
      'contacts': [],
      'bank_payments': [],
    };
    final Map<String, String> tableErrors = {};

    final client = _client;
    if (client == null) {
      debugPrint('[SupabaseSync] pullChanges skipped: client not configured');
      return PullChangesResult(
        data: results,
        tableErrors: const {'client': 'Supabase client not configured'},
      );
    }

    DateTime? maxServerTs;

    Future<void> pullTable(String table) async {
      try {
        var query = client.from(table).select();
        if (lastSyncTimestamp != null && lastSyncTimestamp.isNotEmpty) {
          query = query.gt('updated_at', lastSyncTimestamp);
        }
        final rows = List<Map<String, dynamic>>.from(await query);
        final mapped = rows.map(_mapToCamelCase).toList();
        results[table] = mapped;

        for (final row in mapped) {
          final tsStr = row['updatedAt'] as String?;
          final dt = tsStr != null ? DateTime.tryParse(tsStr)?.toUtc() : null;
          if (dt != null && (maxServerTs == null || dt.isAfter(maxServerTs!))) {
            maxServerTs = dt;
          }
        }
      } on PostgrestException catch (e) {
        final msg = e.code == 'PGRST205'
            ? 'Table "$table" missing in Supabase'
            : e.message;
        tableErrors[table] = msg;
        debugPrint('[SupabaseSync] pullTable($table) error: $e');
      } catch (e) {
        tableErrors[table] = e.toString();
        debugPrint('[SupabaseSync] pullTable($table) error: $e');
      }
    }

    await Future.wait([
      pullTable('parties'),
      pullTable('transactions'),
      pullTable('bag_movements'),
      pullTable('employees'),
      pullTable('attendances'),
      pullTable('employee_payments'),
      pullTable('beneficiaries'),
      pullTable('contacts'),
      pullTable('bank_payments'),
    ]);

    debugPrint('[SupabaseSync] Pull complete: '
        '${results['parties']!.length} parties, '
        '${results['transactions']!.length} txns, '
        '${results['bag_movements']!.length} bags, '
        '${results['employees']!.length} employees, '
        '${results['attendances']!.length} attendances, '
        '${results['employee_payments']!.length} payments, '
        '${results['beneficiaries']!.length} beneficiaries, '
        '${results['contacts']!.length} contacts, '
        '${results['bank_payments']!.length} bank payments'
        '${tableErrors.isNotEmpty ? ' (errors: ${tableErrors.keys.join(', ')})' : ''}');

    return PullChangesResult(
      data: results,
      tableErrors: tableErrors,
      maxServerUpdatedAt: maxServerTs?.toIso8601String(),
    );
  }

  Future<Map<String, List<Map<String, dynamic>>>> pullChanges(
      String? lastSyncTimestamp) async {
    final res = await pullChangesDetailed(lastSyncTimestamp);
    return res.data;
  }

  // ── HELPERS ─────────────────────────────────────────────────────

  Map<String, dynamic> _sanitizeUuidFields(Map<String, dynamic> data) {
    const nullableFkKeys = {
      'beneficiary_id',
      'contact_id',
      'linked_party_id',
      'linked_beneficiary_id',
      'linked_txn_id',
    };
    final out = Map<String, dynamic>.from(data);
    for (final key in nullableFkKeys) {
      if (out.containsKey(key) && out[key] is String) {
        final v = (out[key] as String).trim();
        out[key] = v.isEmpty ? null : v;
      }
    }
    return out;
  }

  Map<String, dynamic> _mapToSnakeCase(Map<String, dynamic> data) {
    final Map<String, dynamic> mapped = {};
    data.forEach((key, value) {
      final snakeKey = key.replaceAllMapped(
          RegExp(r'([A-Z])'), (match) => '_${match.group(1)!.toLowerCase()}');
      mapped[snakeKey] = value;
    });
    return mapped;
  }

  Map<String, dynamic> _mapToCamelCase(Map<String, dynamic> data) {
    final Map<String, dynamic> mapped = {};
    data.forEach((key, value) {
      final camelKey = key.replaceAllMapped(
          RegExp(r'_([a-z])'), (match) => match.group(1)!.toUpperCase());
      mapped[camelKey] = value;
    });
    return mapped;
  }

  // ── KEEP-ALIVE ───────────────────────────────────────────────────

  /// Sends a lightweight keep-alive query to Supabase to prevent inactive pausing.
  Future<bool> pingKeepAlive() async {
    final client = _client;
    if (client == null) {
      debugPrint('[SupabaseSync] pingKeepAlive skipped: client not configured');
      return false;
    }
    try {
      await client.from('parties').select('id').limit(1);
      debugPrint('[SupabaseSync] pingKeepAlive succeeded');
      return true;
    } catch (e) {
      debugPrint('[SupabaseSync] pingKeepAlive error: $e');
      return false;
    }
  }
}
