// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/providers.dart';
import 'features/auth/screens/pin_screen.dart';
import 'services/biometric_auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables safely
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint(
        '[Main] Note: .env file not loaded ($e), using default constants');
  }

  // Initialize Supabase with env or AppConstants fallback
  final supabaseUrl = (dotenv.env['SUPABASE_URL']?.isNotEmpty == true)
      ? dotenv.env['SUPABASE_URL']!
      : AppConstants.defaultSupabaseUrl;
  final supabaseKey = (dotenv.env['SUPABASE_ANON_KEY']?.isNotEmpty == true)
      ? dotenv.env['SUPABASE_ANON_KEY']!
      : AppConstants.defaultSupabaseAnonKey;

  if (supabaseUrl.isNotEmpty && supabaseUrl != 'YOUR_SUPABASE_PROJECT_URL') {
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseKey,
      );
      debugPrint('[Main] Supabase initialized successfully at $supabaseUrl');
    } catch (e) {
      debugPrint('[Main] Supabase initialization error: $e');
    }
  }

  // Force portrait mode — village-friendly
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(const ProviderScope(child: BholaTradersApp()));
}

class BholaTradersApp extends ConsumerStatefulWidget {
  const BholaTradersApp({super.key});

  @override
  ConsumerState<BholaTradersApp> createState() => _BholaTradersAppState();
}

class _BholaTradersAppState extends ConsumerState<BholaTradersApp>
    with WidgetsBindingObserver {
  AppLockTimeout _lockTimeout = AppLockTimeout.immediate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadInitialLockTimeout();
  }

  Future<void> _loadInitialLockTimeout() async {
    final timeout = await ref.read(appLockPreferencesProvider).getLockTimeout();
    if (mounted) _lockTimeout = timeout;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final isAuthenticated = ref.read(isAuthenticatedProvider);
    if (!isAuthenticated) return;

    final guard = ref.read(appLockGuardProvider);
    if (state == AppLifecycleState.paused) {
      if (guard.shouldLockImmediatelyOnPause(_lockTimeout)) {
        guard.clearPaused();
        ref.read(isAppOverlayLockedProvider.notifier).state = true;
      } else {
        guard.recordPaused();
      }
      return;
    }

    if (state == AppLifecycleState.resumed) {
      if (ref.read(isAppOverlayLockedProvider)) {
        guard.clearPaused();
        return;
      }
      if (guard.shouldLockOnResume(timeout: _lockTimeout)) {
        ref.read(isAppOverlayLockedProvider.notifier).state = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<AppLockTimeout>>(appLockTimeoutProvider, (_, next) {
      if (next.hasValue && next.value != null) {
        _lockTimeout = next.value!;
      }
    });

    final isAuthenticated = ref.watch(isAuthenticatedProvider);
    final isOverlayLocked = ref.watch(isAppOverlayLockedProvider);

    return MaterialApp(
      title: 'Bhola Traders',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _StartupRouter(),
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        if (!isAuthenticated || !isOverlayLocked) return child;
        return Stack(
          children: [
            child,
            Positioned.fill(
              child: PopScope(
                canPop: false,
                child: PinScreen(
                  key: const ValueKey('app_lock_overlay'),
                  subtitle: 'ऐप लॉक / App Locked — अनलॉक करें',
                  onUnlocked: () {
                    ref.read(isAppOverlayLockedProvider.notifier).state = false;
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Decides whether to show PIN screen or go straight to home.
/// If app was already authenticated in this session, skip PIN.
class _StartupRouter extends StatefulWidget {
  const _StartupRouter();

  @override
  State<_StartupRouter> createState() => _StartupRouterState();
}

class _StartupRouterState extends State<_StartupRouter> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final prefs = await SharedPreferences.getInstance();
    final pin = prefs.getString('user_pin');
    // If no PIN is set, pre-set the default and let user in directly on first launch
    if (pin == null) {
      await prefs.setString('user_pin', '1234');
    }
    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppTheme.primary,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }
    return const PinScreen();
  }
}
