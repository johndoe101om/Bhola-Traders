// test/biometric_app_lock_test.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:agri_ledger_app/core/theme/app_theme.dart';
import 'package:agri_ledger_app/data/repositories/providers.dart';
import 'package:agri_ledger_app/features/auth/screens/pin_screen.dart';
import 'package:agri_ledger_app/features/settings/screens/settings_screen.dart';
import 'package:agri_ledger_app/main.dart';
import 'package:agri_ledger_app/services/biometric_auth_service.dart';

class _FakeBiometricAuthService implements BiometricAuthService {
  BiometricAvailability availability;
  List<BiometricAttemptResult> queuedResults;
  int authenticateCalls = 0;

  _FakeBiometricAuthService({
    this.availability = BiometricAvailability.available,
    List<BiometricAttemptResult>? queuedResults,
  }) : queuedResults = List.of(queuedResults ??
            const [
              BiometricAttemptResult(status: BiometricAttemptStatus.success)
            ]);

  @override
  Future<BiometricAvailability> checkAvailability() async => availability;

  @override
  Future<BiometricAttemptResult> authenticate({
    required String localizedReason,
    bool biometricOnly = true,
  }) async {
    authenticateCalls++;
    if (queuedResults.isEmpty) {
      return const BiometricAttemptResult(
        status: BiometricAttemptStatus.canceled,
      );
    }
    return queuedResults.removeAt(0);
  }

  @override
  Future<void> stopAuthentication() async {}
}

class _StubLocalAuthPlatform extends LocalAuthPlatform {
  final bool supportsBio;
  final bool deviceSupported;
  final List<BiometricType> enrolled;
  final bool throwMissingPlugin;
  final Object? authenticateError;
  final bool authenticateReturn;

  _StubLocalAuthPlatform({
    this.supportsBio = true,
    this.deviceSupported = true,
    this.enrolled = const [BiometricType.weak],
    this.throwMissingPlugin = false,
    this.authenticateError,
    this.authenticateReturn = true,
  });

  @override
  Future<bool> deviceSupportsBiometrics() async {
    if (throwMissingPlugin) throw MissingPluginException('missing');
    return supportsBio;
  }

  @override
  Future<bool> isDeviceSupported() async => deviceSupported;

  @override
  Future<List<BiometricType>> getEnrolledBiometrics() async => enrolled;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    required Iterable<AuthMessages> authMessages,
    AuthenticationOptions options = const AuthenticationOptions(),
  }) async {
    if (throwMissingPlugin) throw MissingPluginException('missing');
    if (authenticateError != null) throw authenticateError!;
    return authenticateReturn;
  }

  @override
  Future<bool> stopAuthentication() async => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PinValidator & AppLockTimeout whitelist validation', () {
    test('PinValidator accepts only exact 4 digits', () {
      expect(PinValidator.isValid('1234'), isTrue);
      expect(PinValidator.isValid('0000'), isTrue);
      expect(PinValidator.isValid('123'), isFalse);
      expect(PinValidator.isValid('12345'), isFalse);
      expect(PinValidator.isValid('12a4'), isFalse);
      expect(PinValidator.isValid(''), isFalse);
    });

    test('AppLockTimeout.fromStorage whitelists keys and defaults cleanly', () {
      expect(AppLockTimeout.fromStorage('immediate'), AppLockTimeout.immediate);
      expect(AppLockTimeout.fromStorage('30s'), AppLockTimeout.seconds30);
      expect(AppLockTimeout.fromStorage('1m'), AppLockTimeout.minute1);
      expect(
          AppLockTimeout.fromStorage('launch_only'), AppLockTimeout.launchOnly);
      expect(
          AppLockTimeout.fromStorage('invalid_hack'), AppLockTimeout.immediate);
      expect(AppLockTimeout.fromStorage(null), AppLockTimeout.immediate);
    });
  });

  group('BiometricLockGuard lifecycle timing & suppression', () {
    test(
        'locks immediately on pause only for immediate policy when unsuppressed',
        () async {
      final guard = BiometricLockGuard();
      expect(
          guard.shouldLockImmediatelyOnPause(AppLockTimeout.immediate), isTrue);
      expect(guard.shouldLockImmediatelyOnPause(AppLockTimeout.seconds30),
          isFalse);
      expect(guard.shouldLockImmediatelyOnPause(AppLockTimeout.launchOnly),
          isFalse);

      var sawSuppressedInside = false;
      await guard.runWithoutRelock(() async {
        sawSuppressedInside =
            !guard.shouldLockImmediatelyOnPause(AppLockTimeout.immediate);
      });
      expect(sawSuppressedInside, isTrue);
      expect(
          guard.shouldLockImmediatelyOnPause(AppLockTimeout.immediate), isTrue);
    });

    test('restores suppression even when external action throws', () async {
      final guard = BiometricLockGuard();
      await expectLater(
        () => guard.runWithoutRelock(() async => throw StateError('boom')),
        throwsStateError,
      );
      expect(guard.shouldSuppressAutoLock, isFalse);
    });

    test('checks elapsed pause duration accurately for 30s and 1m timeouts',
        () async {
      final guard = BiometricLockGuard();
      final t0 = DateTime(2026, 12, 15, 10, 0, 0);
      guard.recordPaused(now: t0);

      expect(
        guard.shouldLockOnResume(
          timeout: AppLockTimeout.seconds30,
          now: t0.add(const Duration(seconds: 29)),
        ),
        isFalse,
      );

      guard.recordPaused(now: t0);
      expect(
        guard.shouldLockOnResume(
          timeout: AppLockTimeout.seconds30,
          now: t0.add(const Duration(seconds: 30)),
        ),
        isTrue,
      );

      guard.recordPaused(now: t0);
      expect(
        guard.shouldLockOnResume(
          timeout: AppLockTimeout.launchOnly,
          now: t0.add(const Duration(hours: 2)),
        ),
        isFalse,
      );
    });
  });

  group('LocalBiometricAuthService platform behavior & error mapping', () {
    late LocalAuthPlatform originalPlatform;

    setUp(() {
      originalPlatform = LocalAuthPlatform.instance;
    });

    tearDown(() {
      LocalAuthPlatform.instance = originalPlatform;
    });

    test('detects available when weak or fingerprint biometrics are enrolled',
        () async {
      LocalAuthPlatform.instance = _StubLocalAuthPlatform(
        supportsBio: true,
        deviceSupported: true,
        enrolled: const [BiometricType.weak],
      );
      final service = LocalBiometricAuthService();
      expect(
          await service.checkAvailability(), BiometricAvailability.available);
    });

    test('detects notEnrolled and unsupported cleanly without throwing',
        () async {
      LocalAuthPlatform.instance = _StubLocalAuthPlatform(
        supportsBio: true,
        deviceSupported: true,
        enrolled: const [],
      );
      final service = LocalBiometricAuthService();
      expect(
          await service.checkAvailability(), BiometricAvailability.notEnrolled);

      LocalAuthPlatform.instance =
          _StubLocalAuthPlatform(throwMissingPlugin: true);
      expect(
          await service.checkAvailability(), BiometricAvailability.unsupported);
    });

    test('maps LocalAuthException codes safely without raw exception leakage',
        () async {
      LocalAuthPlatform.instance = _StubLocalAuthPlatform(
        authenticateError: const LocalAuthException(
          code: LocalAuthExceptionCode.temporaryLockout,
          description: 'Sensitive internal stack info',
        ),
      );
      final service = LocalBiometricAuthService();
      final res = await service.authenticate(localizedReason: 'Unlock');
      expect(res.succeeded, isFalse);
      expect(res.status, BiometricAttemptStatus.lockout);
      expect(res.message, isNotNull);
      expect(res.message, isNot(contains('Sensitive internal')));

      LocalAuthPlatform.instance =
          _StubLocalAuthPlatform(authenticateReturn: false);
      final failedRes = await service.authenticate(localizedReason: 'Unlock');
      expect(failedRes.succeeded, isFalse);
      expect(failedRes.status, BiometricAttemptStatus.failed);
    });
  });

  group('PinScreen & SettingsScreen biometric widget flows', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({
        'user_pin': '1234',
        'biometric_lock_enabled': true,
        'app_lock_timeout': 'immediate',
      });
    });

    testWidgets(
        'PinScreen auto-prompts fingerprint on launch and unlocks without PIN',
        (tester) async {
      var unlocked = false;
      final fakeBio = _FakeBiometricAuthService(
        availability: BiometricAvailability.available,
        queuedResults: const [
          BiometricAttemptResult(status: BiometricAttemptStatus.success),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            biometricAuthServiceProvider.overrideWithValue(fakeBio),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: PinScreen(
              onUnlocked: () => unlocked = true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(fakeBio.authenticateCalls, equals(1));
      expect(unlocked, isTrue);
    });

    testWidgets(
        'PinScreen falls back to PIN or manual fingerprint retry after cancel',
        (tester) async {
      var unlocked = false;
      final fakeBio = _FakeBiometricAuthService(
        availability: BiometricAvailability.available,
        queuedResults: const [
          BiometricAttemptResult(status: BiometricAttemptStatus.canceled),
          BiometricAttemptResult(status: BiometricAttemptStatus.success),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            biometricAuthServiceProvider.overrideWithValue(fakeBio),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: PinScreen(
              onUnlocked: () => unlocked = true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(unlocked, isFalse);
      expect(find.byIcon(Icons.fingerprint_rounded), findsAtLeastNWidgets(1));

      // Tap fingerprint key / chip to retry and unlock cleanly.
      await tester.tap(find.byIcon(Icons.fingerprint_rounded).first);
      await tester.pumpAndSettle();
      expect(fakeBio.authenticateCalls, equals(2));
      expect(unlocked, isTrue);
    });

    testWidgets('PinScreen unlocks via 4-digit PIN when biometric disabled',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'user_pin': '4321',
        'biometric_lock_enabled': false,
      });
      var unlocked = false;
      final fakeBio = _FakeBiometricAuthService(
        availability: BiometricAvailability.available,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            biometricAuthServiceProvider.overrideWithValue(fakeBio),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: PinScreen(
              onUnlocked: () => unlocked = true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(fakeBio.authenticateCalls, equals(0));
      expect(find.byIcon(Icons.fingerprint_rounded), findsNothing);

      for (final d in ['4', '3', '2', '1']) {
        await tester.tap(find.text(d));
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pumpAndSettle();
      expect(unlocked, isTrue);
    });

    testWidgets(
        'SettingsScreen toggles fingerprint lock with confirmation and updates auto-lock timeout',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'user_pin': '1234',
        'biometric_lock_enabled': false,
        'app_lock_timeout': 'immediate',
      });
      final fakeBio = _FakeBiometricAuthService(
        availability: BiometricAvailability.available,
        queuedResults: const [
          BiometricAttemptResult(status: BiometricAttemptStatus.success),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            biometricAuthServiceProvider.overrideWithValue(fakeBio),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final bioSwitch = find.widgetWithText(
          SwitchListTile, 'फिंगरप्रिंट अनलॉक / Fingerprint Unlock');
      await tester.scrollUntilVisible(
        bioSwitch,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(bioSwitch);
      await tester.pumpAndSettle();

      expect(fakeBio.authenticateCalls, equals(1));
      expect(await const AppLockPreferences().isBiometricEnabled(), isTrue);

      final timeoutTile =
          find.widgetWithText(ListTile, 'ऑटो ऐप लॉक / Auto-Lock App');
      await tester.ensureVisible(timeoutTile);
      await tester.tap(timeoutTile);
      await tester.pumpAndSettle();

      await tester.tap(find.text('1 मिनट बाद / After 1 Minute'));
      await tester.pumpAndSettle();

      expect(await const AppLockPreferences().getLockTimeout(),
          AppLockTimeout.minute1);
    });

    testWidgets(
        'BholaTradersApp re-locks on pause and auto-prompts fingerprint on resume',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'user_pin': '1234',
        'biometric_lock_enabled': true,
        'app_lock_timeout': 'immediate',
      });
      final fakeBio = _FakeBiometricAuthService(
        availability: BiometricAvailability.available,
        queuedResults: const [
          BiometricAttemptResult(status: BiometricAttemptStatus.canceled),
          BiometricAttemptResult(status: BiometricAttemptStatus.success),
        ],
      );

      final container = ProviderContainer(
        overrides: [
          biometricAuthServiceProvider.overrideWithValue(fakeBio),
          // Pretend user already unlocked initial startup PinScreen into app
          isAuthenticatedProvider.overrideWith((ref) => true),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BholaTradersApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      // Cancel initial startup PinScreen biometric, then simulate backgrounding
      expect(container.read(isAppOverlayLockedProvider), isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(container.read(isAppOverlayLockedProvider), isTrue);
      expect(find.byKey(const ValueKey('app_lock_overlay')), findsOneWidget);

      // Resuming triggers fingerprint scan automatically and unlocks overlay
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));

      expect(fakeBio.authenticateCalls, equals(2));
      expect(container.read(isAppOverlayLockedProvider), isFalse);
      expect(find.byKey(const ValueKey('app_lock_overlay')), findsNothing);
    });
  });
}
