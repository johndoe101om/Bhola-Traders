// lib/services/biometric_auth_service.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device biometric hardware & enrollment state.
enum BiometricAvailability { available, notEnrolled, unsupported }

/// Outcome of a biometric unlock attempt.
enum BiometricAttemptStatus {
  success,
  canceled,
  failed,
  lockout,
  notEnrolled,
  unavailable,
}

/// Safe structured result returned to UI without exposing platform exceptions.
@immutable
class BiometricAttemptResult {
  final BiometricAttemptStatus status;
  final String? message;

  const BiometricAttemptResult({
    required this.status,
    this.message,
  });

  bool get succeeded => status == BiometricAttemptStatus.success;
}

/// Mobile App Lock background timeout policy.
enum AppLockTimeout {
  immediate(
    'immediate',
    Duration.zero,
    'तुरंत / Immediately',
    'ऐप से बाहर जाते ही लॉक हो जाएगा',
  ),
  seconds30(
    '30s',
    Duration(seconds: 30),
    '30 सेकंड बाद / After 30 Seconds',
    '30 सेकंड बाद वापस आने पर लॉक लगेगा',
  ),
  minute1(
    '1m',
    Duration(minutes: 1),
    '1 मिनट बाद / After 1 Minute',
    '1 मिनट बाद वापस आने पर लॉक लगेगा',
  ),
  launchOnly(
    'launch_only',
    null,
    'केवल ऐप खुलने पर / App Launch Only',
    'सिर्फ ऐप खोलते समय पासवर्ड/फिंगरप्रिंट पूछेगा',
  );

  final String storageKey;
  final Duration? duration;
  final String label;
  final String description;

  const AppLockTimeout(
    this.storageKey,
    this.duration,
    this.label,
    this.description,
  );

  /// Whitelist parser preventing untrusted preference values.
  static AppLockTimeout fromStorage(String? raw) {
    for (final value in values) {
      if (value.storageKey == raw) return value;
    }
    return AppLockTimeout.immediate;
  }
}

/// Input validation for 4-digit numeric PIN codes.
class PinValidator {
  static final RegExp _pinRegex = RegExp(r'^\d{4}$');

  static bool isValid(String pin) => _pinRegex.hasMatch(pin);
}

/// Tracks pause/resume timing and temporarily suppresses auto-lock during
/// intentional in-app OS pickers or an active biometric prompt.
class BiometricLockGuard {
  int _suppressedDepth = 0;
  bool _biometricPromptActive = false;
  DateTime? _pausedAt;

  bool get shouldSuppressAutoLock =>
      _suppressedDepth > 0 || _biometricPromptActive;

  bool get isBiometricPromptActive => _biometricPromptActive;

  void recordPaused({DateTime? now}) {
    if (shouldSuppressAutoLock) return;
    _pausedAt ??= now ?? DateTime.now();
  }

  void clearPaused() {
    _pausedAt = null;
  }

  bool shouldLockImmediatelyOnPause(AppLockTimeout timeout) =>
      timeout == AppLockTimeout.immediate && !shouldSuppressAutoLock;

  bool shouldLockOnResume({
    required AppLockTimeout timeout,
    DateTime? now,
  }) {
    final pausedAt = _pausedAt;
    _pausedAt = null;
    if (shouldSuppressAutoLock || pausedAt == null) return false;
    final limit = timeout.duration;
    if (limit == null) return false;
    final current = now ?? DateTime.now();
    return current.difference(pausedAt) >= limit;
  }

  Future<T> runWithoutRelock<T>(Future<T> Function() action) async {
    _suppressedDepth++;
    _pausedAt = null;
    try {
      return await action();
    } finally {
      _suppressedDepth = _suppressedDepth > 0 ? _suppressedDepth - 1 : 0;
      _pausedAt = null;
    }
  }

  Future<T> runBiometricPrompt<T>(Future<T> Function() action) async {
    _biometricPromptActive = true;
    _pausedAt = null;
    try {
      return await action();
    } finally {
      _biometricPromptActive = false;
      _pausedAt = null;
    }
  }
}

/// Abstraction for local biometric verification (enables dependency injection
/// and clean deterministic widget/unit testing).
abstract class BiometricAuthService {
  Future<BiometricAvailability> checkAvailability();

  Future<BiometricAttemptResult> authenticate({
    required String localizedReason,
    bool biometricOnly = true,
  });

  Future<void> stopAuthentication();
}

/// Production [BiometricAuthService] backed by `local_auth`.
class LocalBiometricAuthService implements BiometricAuthService {
  final LocalAuthentication _auth;
  final BiometricLockGuard? _guard;

  LocalBiometricAuthService({
    LocalAuthentication? auth,
    BiometricLockGuard? guard,
  })  : _auth = auth ?? LocalAuthentication(),
        _guard = guard;

  @override
  Future<BiometricAvailability> checkAvailability() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final supported = await _auth.isDeviceSupported();
      if (!canCheck && !supported) {
        return BiometricAvailability.unsupported;
      }

      final enrolled = await _auth.getAvailableBiometrics();
      if (enrolled.isNotEmpty) {
        return BiometricAvailability.available;
      }
      return canCheck
          ? BiometricAvailability.notEnrolled
          : BiometricAvailability.unsupported;
    } on MissingPluginException {
      return BiometricAvailability.unsupported;
    } on PlatformException {
      return BiometricAvailability.unsupported;
    } on LocalAuthException {
      return BiometricAvailability.unsupported;
    } catch (_) {
      return BiometricAvailability.unsupported;
    }
  }

  @override
  Future<BiometricAttemptResult> authenticate({
    required String localizedReason,
    bool biometricOnly = true,
  }) async {
    final trimmedReason = localizedReason.trim().isEmpty
        ? 'Unlock Bhola Traders / ऐप अनलॉक करें'
        : localizedReason.trim();

    Future<bool> invokePrompt() => _auth.authenticate(
          localizedReason: trimmedReason,
          biometricOnly: biometricOnly,
          sensitiveTransaction: true,
          persistAcrossBackgrounding: true,
          authMessages: const <AuthMessages>[
            AndroidAuthMessages(
              signInTitle: 'Unlock Bhola Traders / ऐप खोलें',
              signInHint: 'Touch fingerprint sensor / फिंगरप्रिंट लगाएं',
              cancelButton: 'Use PIN / PIN डालें',
            ),
          ],
        );

    try {
      final passed = _guard != null
          ? await _guard.runBiometricPrompt(invokePrompt)
          : await invokePrompt();
      return passed
          ? const BiometricAttemptResult(status: BiometricAttemptStatus.success)
          : const BiometricAttemptResult(
              status: BiometricAttemptStatus.failed,
              message: 'फिंगरप्रिंट मेल नहीं खाया / Fingerprint not recognized',
            );
    } on LocalAuthException catch (e) {
      return _mapAuthException(e);
    } on MissingPluginException {
      return const BiometricAttemptResult(
        status: BiometricAttemptStatus.unavailable,
        message:
            'इस डिवाइस पर बायोमेट्रिक उपलब्ध नहीं है / Biometric unavailable',
      );
    } on PlatformException {
      return const BiometricAttemptResult(
        status: BiometricAttemptStatus.unavailable,
        message: 'बायोमेट्रिक शुरू नहीं हो सका, PIN डालें / Use PIN instead',
      );
    } catch (_) {
      return const BiometricAttemptResult(
        status: BiometricAttemptStatus.failed,
        message: 'कृपया PIN डालकर खोलें / Please enter PIN to unlock',
      );
    }
  }

  BiometricAttemptResult _mapAuthException(LocalAuthException e) {
    switch (e.code) {
      case LocalAuthExceptionCode.userCanceled:
      case LocalAuthExceptionCode.systemCanceled:
      case LocalAuthExceptionCode.timeout:
      case LocalAuthExceptionCode.userRequestedFallback:
      case LocalAuthExceptionCode.authInProgress:
        return const BiometricAttemptResult(
          status: BiometricAttemptStatus.canceled,
        );
      case LocalAuthExceptionCode.temporaryLockout:
      case LocalAuthExceptionCode.biometricLockout:
        return const BiometricAttemptResult(
          status: BiometricAttemptStatus.lockout,
          message:
              'कई गलत प्रयास — कृपया PIN डालें / Too many attempts — use PIN',
        );
      case LocalAuthExceptionCode.noBiometricsEnrolled:
      case LocalAuthExceptionCode.noCredentialsSet:
        return const BiometricAttemptResult(
          status: BiometricAttemptStatus.notEnrolled,
          message:
              'फ़ोन सेटिंग में फिंगरप्रिंट जोड़ें / Enroll fingerprint in Settings',
        );
      case LocalAuthExceptionCode.noBiometricHardware:
      case LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable:
      case LocalAuthExceptionCode.uiUnavailable:
      case LocalAuthExceptionCode.deviceError:
      case LocalAuthExceptionCode.unknownError:
        return const BiometricAttemptResult(
          status: BiometricAttemptStatus.unavailable,
          message:
              'बायोमेट्रिक उपलब्ध नहीं — PIN डालें / Biometric unavailable — use PIN',
        );
    }
  }

  @override
  Future<void> stopAuthentication() async {
    try {
      await _auth.stopAuthentication();
    } catch (_) {
      // Safe no-op on unsupported/headless environments.
    }
  }
}

/// Manages local App Lock & PIN settings cleanly.
class AppLockPreferences {
  static const String biometricEnabledKey = 'biometric_lock_enabled';
  static const String appLockTimeoutKey = 'app_lock_timeout';
  static const String userPinKey = 'user_pin';
  static const String defaultPin = '1234';

  const AppLockPreferences();

  Future<bool> isBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(biometricEnabledKey) ?? true;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(biometricEnabledKey, enabled);
  }

  Future<AppLockTimeout> getLockTimeout() async {
    final prefs = await SharedPreferences.getInstance();
    return AppLockTimeout.fromStorage(prefs.getString(appLockTimeoutKey));
  }

  Future<void> setLockTimeout(AppLockTimeout timeout) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(appLockTimeoutKey, timeout.storageKey);
  }

  Future<bool> verifyPin(String entered) async {
    if (!PinValidator.isValid(entered)) return false;
    final prefs = await SharedPreferences.getInstance();
    final savedPin = prefs.getString(userPinKey) ?? defaultPin;
    if (entered != savedPin) return false;
    await prefs.setString(userPinKey, savedPin);
    return true;
  }
}

/// Shared singleton providers so the app lifecycle lock guard and preference
/// repository are shared cleanly without circular imports.
final appLockGuardProvider =
    Provider<BiometricLockGuard>((ref) => BiometricLockGuard());

final appLockPreferencesProvider =
    Provider<AppLockPreferences>((ref) => const AppLockPreferences());
