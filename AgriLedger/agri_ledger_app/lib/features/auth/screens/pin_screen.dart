// lib/features/auth/screens/pin_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/providers.dart';
import '../../../services/biometric_auth_service.dart';
import '../../home/screens/home_screen.dart';

class PinScreen extends ConsumerStatefulWidget {
  final VoidCallback? onUnlocked;
  final bool autoPromptBiometric;
  final String? subtitle;

  const PinScreen({
    super.key,
    this.onUnlocked,
    this.autoPromptBiometric = true,
    this.subtitle,
  });

  @override
  ConsumerState<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends ConsumerState<PinScreen>
    with WidgetsBindingObserver {
  String _entered = '';
  bool _error = false;
  String? _statusMessage;
  bool _loading = false;
  bool _biometricAvailable = false;
  bool _biometricBusy = false;
  bool _autoPromptTried = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initBiometric();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        widget.autoPromptBiometric &&
        _biometricAvailable &&
        !_autoPromptTried &&
        !_biometricBusy) {
      _autoPromptTried = true;
      _authenticateBiometric();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _initBiometric() async {
    final bioService = ref.read(biometricAuthServiceProvider);
    final lockPrefs = ref.read(appLockPreferencesProvider);

    final availability = await bioService.checkAvailability();
    final enabled = await lockPrefs.isBiometricEnabled();
    final canUse = availability == BiometricAvailability.available && enabled;
    if (!mounted) return;

    setState(() => _biometricAvailable = canUse);

    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final inForeground =
        lifecycle == null || lifecycle == AppLifecycleState.resumed;
    if (canUse &&
        widget.autoPromptBiometric &&
        inForeground &&
        !_autoPromptTried) {
      _autoPromptTried = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _authenticateBiometric();
      });
    }
  }

  Future<void> _authenticateBiometric() async {
    if (_biometricBusy || _loading || !_biometricAvailable) return;
    setState(() {
      _biometricBusy = true;
      _error = false;
      _statusMessage = null;
    });

    final result = await ref.read(biometricAuthServiceProvider).authenticate(
          localizedReason: 'Bhola Traders खोलने के लिए फिंगरप्रिंट लगाएं',
          biometricOnly: true,
        );
    if (!mounted) return;

    if (result.succeeded) {
      _completeUnlock();
      return;
    }

    setState(() {
      _biometricBusy = false;
      if (result.status == BiometricAttemptStatus.failed ||
          result.status == BiometricAttemptStatus.lockout) {
        _error = true;
        _statusMessage = result.message;
      } else if (result.status != BiometricAttemptStatus.canceled &&
          result.message != null) {
        _statusMessage = result.message;
      }
    });
  }

  void _onDigit(String digit) {
    if (_entered.length >= 4 || _loading) return;
    setState(() {
      _entered += digit;
      _error = false;
      _statusMessage = null;
    });
    if (_entered.length == 4) _verifyPin();
  }

  void _onDelete() {
    if (_entered.isEmpty || _loading) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  Future<void> _verifyPin() async {
    setState(() => _loading = true);
    final ok = await ref.read(appLockPreferencesProvider).verifyPin(_entered);
    await Future.delayed(const Duration(milliseconds: 250));

    if (!mounted) return;
    if (ok) {
      _completeUnlock();
    } else {
      setState(() {
        _error = true;
        _statusMessage = '❌ गलत PIN / Wrong PIN';
        _entered = '';
        _loading = false;
      });
    }
  }

  void _completeUnlock() {
    ref.read(isAuthenticatedProvider.notifier).state = true;
    ref.read(isAppOverlayLockedProvider.notifier).state = false;
    if (!mounted) return;
    if (widget.onUnlocked != null) {
      setState(() {
        _loading = false;
        _biometricBusy = false;
        _entered = '';
      });
      widget.onUnlocked!();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  String _promptText() {
    if (_statusMessage != null) return _statusMessage!;
    if (_error) return '❌ गलत PIN / Wrong PIN';
    if (_biometricAvailable) {
      return 'फिंगरप्रिंट लगाएं या PIN डालें / Fingerprint or PIN';
    }
    return 'PIN डालें / Enter PIN';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxHeight < 720;
            final isVeryCompact = constraints.maxHeight < 620;
            final logoSize = isVeryCompact ? 64.0 : (isCompact ? 80.0 : 110.0);
            final topSpacing = isVeryCompact ? 14.0 : (isCompact ? 22.0 : 44.0);
            final midSpacing = isVeryCompact ? 14.0 : (isCompact ? 20.0 : 34.0);
            final keySize = isVeryCompact ? 56.0 : (isCompact ? 64.0 : 76.0);
            final horizontalPadding = constraints.maxWidth < 360 ? 16.0 : 36.0;

            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      SizedBox(height: topSpacing),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset('assets/images/logo.png',
                            width: logoSize, height: logoSize),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Bhola Traders',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isCompact ? 26 : 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        widget.subtitle ?? 'Trust • Quality • Growth',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 15),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: midSpacing),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          _promptText(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _error ? Colors.red[200] : Colors.white70,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _PinDotsRow(enteredLength: _entered.length),
                      if (_biometricAvailable &&
                          !_loading &&
                          !isVeryCompact) ...[
                        const SizedBox(height: 14),
                        TextButton.icon(
                          onPressed:
                              _biometricBusy ? null : _authenticateBiometric,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.16),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          icon: const Icon(Icons.fingerprint_rounded, size: 22),
                          label: Text(
                            _biometricBusy
                                ? 'स्कैन हो रहा है... / Scanning...'
                                : 'फिंगरप्रिंट से खोलें / Fingerprint',
                            style: const TextStyle(
                                fontSize: 13.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                      const Spacer(),
                      if (_loading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      else
                        _NumPad(
                          onDigit: _onDigit,
                          onDelete: _onDelete,
                          showBiometricKey: _biometricAvailable,
                          onBiometricTap:
                              _biometricBusy ? null : _authenticateBiometric,
                          keySize: keySize,
                          horizontalPadding: horizontalPadding,
                        ),
                      SizedBox(height: isCompact ? 14 : 28),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PinDotsRow extends StatelessWidget {
  final int enteredLength;
  const _PinDotsRow({required this.enteredLength});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        4,
        (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i < enteredLength ? Colors.white : Colors.white30,
          ),
        ),
      ),
    );
  }
}

class _NumPad extends StatelessWidget {
  final void Function(String) onDigit;
  final VoidCallback onDelete;
  final bool showBiometricKey;
  final VoidCallback? onBiometricTap;
  final double keySize;
  final double horizontalPadding;

  const _NumPad({
    required this.onDigit,
    required this.onDelete,
    this.showBiometricKey = false,
    this.onBiometricTap,
    this.keySize = 72,
    this.horizontalPadding = 40,
  });

  @override
  Widget build(BuildContext context) {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      [showBiometricKey ? 'bio' : '', '0', '⌫'],
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: keys
            .map((row) => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: row.map((k) {
                    if (k == 'bio') {
                      return _BiometricKey(
                        size: keySize,
                        onTap: onBiometricTap,
                      );
                    }
                    return _NumKey(
                      label: k,
                      size: keySize,
                      onTap: k == '⌫' || k.isEmpty ? null : () => onDigit(k),
                      onDeleteTap: k == '⌫' ? onDelete : null,
                    );
                  }).toList(),
                ))
            .toList(),
      ),
    );
  }
}

class _BiometricKey extends StatelessWidget {
  final double size;
  final VoidCallback? onTap;

  const _BiometricKey({required this.size, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Unlock with Fingerprint / फिंगरप्रिंट से खोलें',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          margin: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.22),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.fingerprint_rounded,
            color: Colors.white,
            size: size * 0.45,
          ),
        ),
      ),
    );
  }
}

class _NumKey extends StatelessWidget {
  final String label;
  final double size;
  final VoidCallback? onTap;
  final VoidCallback? onDeleteTap;

  const _NumKey({
    required this.label,
    this.size = 72,
    this.onTap,
    this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return SizedBox(width: size, height: size);

    return GestureDetector(
      onTap: onTap ?? onDeleteTap,
      child: Container(
        width: size,
        height: size,
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.15),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.35,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
