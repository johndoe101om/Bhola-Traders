// lib/features/settings/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../core/sync/sync_providers.dart';

import '../../../data/repositories/providers.dart';
import '../../../services/biometric_auth_service.dart';
import '../../receipts/screens/printer_setup_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _businessName = 'Bhola Traders';
  String _serverUrl = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) {
        setState(() {
          _businessName = prefs.getString('business_name') ?? 'Bhola Traders';
          _serverUrl =
              prefs.getString('server_url') ?? 'http://192.168.1.11:5000';
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint('[Settings] Failed to load prefs: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _savePrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('business_name', _businessName);
      await prefs.setString('server_url', _serverUrl);
    } catch (e) {
      debugPrint('[Settings] Failed to save prefs: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('⚙️ सेटिंग / Settings')),
      body: ListView(
        children: [
          // ── BUSINESS ─────────────────────────────────────────────
          const _SectionHeader('व्यापार / Business'),
          _SettingTile(
            icon: Icons.store_rounded,
            label: 'व्यापार का नाम / Business Name',
            value: _businessName,
            onTap: () => _editText(
              context,
              title: 'Business Name',
              initial: _businessName,
              onSave: (v) async {
                setState(() => _businessName = v);
                await _savePrefs();
              },
            ),
          ),

          // Sync status — wrapped in safe builder
          _SyncSection(),

          // ── PRINTER ───────────────────────────────────────────────
          const _SectionHeader('प्रिंटर / Printer'),
          ListTile(
            leading: const Icon(Icons.print_rounded, color: AppTheme.primary),
            title: const Text('Bluetooth Thermal Printer',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            subtitle: const Text('Setup & test your receipt printer'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrinterSetupScreen()),
            ),
          ),

          // ── SECURITY ──────────────────────────────────────────────
          const _SectionHeader('सुरक्षा / Security'),
          ListTile(
            leading: const Icon(Icons.lock_rounded, color: AppTheme.primary),
            title: const Text('PIN बदलें / Change PIN',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            subtitle: const Text('Change your 4-digit login PIN'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _changePinDialog(context),
          ),
          const _BiometricSecuritySection(),

          // ── DATA ──────────────────────────────────────────────────
          const _SectionHeader('डेटा / Data'),
          _ClearSyncQueueTile(),

          // ── ABOUT ─────────────────────────────────────────────────
          const _SectionHeader('जानकारी / About'),
          const ListTile(
            leading: Icon(Icons.storefront_rounded, color: AppTheme.primary),
            title: Text('Bhola Traders',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            subtitle: Text('Version 1.0.0 • Phase 4\nTrust • Quality • Growth'),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Future<void> _editText(
    BuildContext context, {
    required String title,
    String? hint,
    required String initial,
    required Future<void> Function(String) onSave,
  }) async {
    final ctrl = TextEditingController(text: initial);
    await showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(hintText: hint ?? 'Enter $title'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.trim().isNotEmpty) {
                await onSave(ctrl.text.trim());
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _changePinDialog(BuildContext context) async {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final oldFocus = FocusNode();
    final newFocus = FocusNode();
    final confirmFocus = FocusNode();

    await showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        scrollable: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        title: const Row(
          children: [
            Icon(Icons.lock_rounded, color: AppTheme.primary),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'PIN बदलें / Change PIN',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: oldCtrl,
                focusNode: oldFocus,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                textInputAction: TextInputAction.next,
                scrollPadding: const EdgeInsets.only(bottom: 80),
                onChanged: (val) {
                  if (val.length == 4) newFocus.requestFocus();
                },
                decoration: const InputDecoration(
                  labelText: 'Current PIN / वर्तमान PIN',
                  counterText: '',
                  prefixIcon: Icon(Icons.lock_outline_rounded, size: 20),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: newCtrl,
                focusNode: newFocus,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                textInputAction: TextInputAction.next,
                scrollPadding: const EdgeInsets.only(bottom: 80),
                onChanged: (val) {
                  if (val.length == 4) confirmFocus.requestFocus();
                },
                decoration: const InputDecoration(
                  labelText: 'New PIN / नया PIN',
                  counterText: '',
                  prefixIcon: Icon(Icons.pin_outlined, size: 20),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: confirmCtrl,
                focusNode: confirmFocus,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                textInputAction: TextInputAction.done,
                scrollPadding: const EdgeInsets.only(bottom: 140),
                decoration: const InputDecoration(
                  labelText: 'Confirm New PIN / नया PIN दोबारा डालें',
                  counterText: '',
                  prefixIcon:
                      Icon(Icons.check_circle_outline_rounded, size: 20),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel / रद्द करें'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              try {
                final prefs = await SharedPreferences.getInstance();
                final current = prefs.getString('user_pin') ?? '1234';
                if (oldCtrl.text != current) {
                  if (dialogCtx.mounted) {
                    showError(
                        dialogCtx, 'Current PIN is wrong / वर्तमान PIN गलत है');
                  }
                  return;
                }
                if (!PinValidator.isValid(newCtrl.text)) {
                  if (dialogCtx.mounted) {
                    showError(dialogCtx,
                        'PIN must be 4 digits / PIN 4 अंकों का होना चाहिए');
                  }
                  return;
                }
                if (newCtrl.text != confirmCtrl.text) {
                  if (dialogCtx.mounted) {
                    showError(dialogCtx,
                        'PINs do not match / दोनों PIN मेल नहीं खा रहे');
                  }
                  return;
                }
                await prefs.setString('user_pin', newCtrl.text);
                if (dialogCtx.mounted) {
                  Navigator.pop(dialogCtx);
                  showSuccess(context,
                      'PIN changed successfully! / PIN सफलतापूर्वक बदल गया!');
                }
              } catch (e) {
                debugPrint('[Settings] Change PIN error: $e');
                if (dialogCtx.mounted) {
                  showError(dialogCtx, 'An error occurred');
                }
              }
            },
            child: const Text('Change / बदलें'),
          ),
        ],
      ),
    );
  }
}

// ── SYNC SECTION (isolated to prevent crashes) ────────────────────────

class _SyncSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Isolate Riverpod providers in a Consumer so errors don't crash the page
    return Consumer(
      builder: (context, ref, child) {
        try {
          final engine = ref.watch(syncEngineProvider);
          final syncCountAsync = ref.watch(syncCountProvider);
          final syncCount = syncCountAsync.valueOrNull ?? 0;
          final isBusy = engine.state.isBusy;
          final isOnline = engine.isOnline;

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppTheme.divider),
            ),
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.sync_rounded,
                          color: AppTheme.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'सिंक स्थिति / Sync Status',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              engine.statusText,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            if (engine.state.lastError != null &&
                                engine.state.lastError!.isNotEmpty)
                              Text(
                                engine.state.lastError!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppTheme.moneyOut,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isOnline
                              ? Colors.green.shade50
                              : Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isOnline
                                ? Colors.green.shade300
                                : Colors.orange.shade300,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 8,
                              color: isOnline ? Colors.green : Colors.orange,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isOnline ? 'Online' : 'Offline',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isOnline
                                    ? Colors.green.shade800
                                    : Colors.orange.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: syncCount > 0
                          ? Colors.orange.shade50
                          : Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: syncCount > 0
                            ? Colors.orange.shade200
                            : Colors.green.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          syncCount > 0
                              ? Icons.pending_actions_rounded
                              : Icons.check_circle_rounded,
                          size: 18,
                          color: syncCount > 0
                              ? Colors.orange.shade800
                              : Colors.green.shade700,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            syncCount > 0
                                ? '$syncCount प्रविष्टियां अपलोड के लिए बाकी हैं'
                                : 'सभी डेटा सिंक है / All data synced',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: syncCount > 0
                                  ? Colors.orange.shade900
                                  : Colors.green.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ElevatedButton.icon(
                      onPressed: isBusy
                          ? null
                          : () async {
                              try {
                                final result =
                                    await engine.syncNow(force: true);
                                if (context.mounted) {
                                  if (result.success) {
                                    if (result.pushed > 0 ||
                                        result.pulled > 0) {
                                      showSuccess(context,
                                          'Synced! ↑${result.pushed} ↓${result.pulled}');
                                    } else {
                                      showSuccess(
                                          context, 'Already up to date ✓');
                                    }
                                  } else {
                                    showError(context,
                                        result.message ?? 'Sync failed');
                                  }
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  showError(context, 'Sync error occurred');
                                }
                              }
                            },
                      icon: isBusy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(
                        isBusy
                            ? 'सिंक हो रहा है... / Syncing...'
                            : 'अभी सिंक करें / Sync Now',
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        } catch (e) {
          debugPrint('[Settings] SyncEngine not available: $e');
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.divider),
            ),
            child: const Row(
              children: [
                Icon(Icons.sync_disabled_rounded, color: Colors.grey),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Sync engine not ready. Restart app to retry.',
                    style:
                        TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }
}

// ── CLEAR SYNC QUEUE (isolated) ──────────────────────────────────────

class _ClearSyncQueueTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        int syncCount = 0;
        try {
          syncCount = ref.watch(syncCountProvider).valueOrNull ?? 0;
        } catch (_) {}

        return ListTile(
          leading: Icon(Icons.delete_outline_rounded, color: Colors.red[400]),
          title: Text('सभी pending sync हटाएं',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.red[400])),
          subtitle: Text(syncCount > 0
              ? 'Clear $syncCount stuck sync queue items'
              : 'No pending sync items'),
          onTap: () async {
            final ok = await confirmDialog(
              context,
              title: 'Clear Sync Queue?',
              message: 'This will delete $syncCount pending sync items. '
                  'Your local data is safe.',
            );
            if (ok) {
              try {
                await ref.read(localDatabaseProvider).clearAllSyncQueue();
                if (context.mounted) showSuccess(context, 'Sync queue cleared');
              } catch (e) {
                if (context.mounted) showError(context, 'An error occurred');
              }
            }
          },
        );
      },
    );
  }
}

// ── BIOMETRIC & MOBILE APP LOCK SECTION ──────────────────────────────

class _BiometricSecuritySection extends ConsumerWidget {
  const _BiometricSecuritySection();

  Future<void> _toggleFingerprint(
    BuildContext context,
    WidgetRef ref,
    BiometricAvailability availability,
    bool enable,
  ) async {
    if (enable && availability != BiometricAvailability.available) {
      final msg = availability == BiometricAvailability.notEnrolled
          ? 'फ़ोन की सेटिंग में पहले फिंगरप्रिंट जोड़ें / Enroll fingerprint in device Settings first'
          : 'इस डिवाइस पर फिंगरप्रिंट उपलब्ध नहीं है / Biometrics unsupported';
      showError(context, msg);
      return;
    }

    if (enable) {
      final res = await ref.read(biometricAuthServiceProvider).authenticate(
            localizedReason: 'फिंगरप्रिंट अनलॉक चालू करने की पुष्टि करें',
            biometricOnly: true,
          );
      if (!context.mounted) return;
      if (!res.succeeded) {
        if (res.message != null) showError(context, res.message!);
        return;
      }
    }

    await ref.read(appLockPreferencesProvider).setBiometricEnabled(enable);
    ref.invalidate(biometricLockEnabledProvider);
    if (!context.mounted) return;
    showSuccess(
      context,
      enable
          ? 'फिंगरप्रिंट अनलॉक चालू हो गया / Fingerprint unlock enabled'
          : 'फिंगरप्रिंट अनलॉक बंद हो गया / Fingerprint unlock disabled',
    );
  }

  Future<void> _pickTimeout(
    BuildContext context,
    WidgetRef ref,
    AppLockTimeout current,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Text(
                  'मोबाइल ऐप लॉक समय / Auto-Lock Timing',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              const Divider(height: 1),
              for (final option in AppLockTimeout.values)
                ListTile(
                  leading: Icon(
                    option == current
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: option == current
                        ? AppTheme.primary
                        : AppTheme.textSecondary,
                  ),
                  title: Text(option.label,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(option.description,
                      style: const TextStyle(fontSize: 12.5)),
                  onTap: () async {
                    await ref
                        .read(appLockPreferencesProvider)
                        .setLockTimeout(option);
                    ref.invalidate(appLockTimeoutProvider);
                    if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _biometricSubtitle(BiometricAvailability availability, bool enabled) {
    return switch (availability) {
      BiometricAvailability.available => enabled
          ? 'चालू — हर बार पासवर्ड नहीं डालना पड़ेगा / Enabled'
          : 'बंद — केवल 4-अंकों का PIN उपयोग होगा / Disabled',
      BiometricAvailability.notEnrolled =>
        'फ़ोन में पहले फिंगरप्रिंट जोड़ें / Enroll fingerprint in Settings',
      BiometricAvailability.unsupported =>
        'इस डिवाइस पर उपलब्ध नहीं / Not available on this device',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availability = ref.watch(biometricAvailabilityProvider).valueOrNull ??
        BiometricAvailability.unsupported;
    final bioEnabled =
        ref.watch(biometricLockEnabledProvider).valueOrNull ?? true;
    final lockTimeout = ref.watch(appLockTimeoutProvider).valueOrNull ??
        AppLockTimeout.immediate;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SwitchListTile(
          secondary: const Icon(
            Icons.fingerprint_rounded,
            color: AppTheme.primary,
            size: 28,
          ),
          activeThumbColor: AppTheme.primary,
          title: const Text(
            'फिंगरप्रिंट अनलॉक / Fingerprint Unlock',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(_biometricSubtitle(availability, bioEnabled)),
          value: availability == BiometricAvailability.available && bioEnabled,
          onChanged: (val) =>
              _toggleFingerprint(context, ref, availability, val),
        ),
        ListTile(
          leading: const Icon(Icons.timer_outlined, color: AppTheme.primary),
          title: const Text(
            'ऑटो ऐप लॉक / Auto-Lock App',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(lockTimeout.label),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _pickTimeout(context, ref, lockTimeout),
        ),
        ListTile(
          leading:
              const Icon(Icons.phonelink_lock_rounded, color: AppTheme.primary),
          title: const Text(
            'अभी लॉक करें / Lock App Now',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          subtitle: const Text('फ़ोन की तरह तुरंत लॉक स्क्रीन दिखाएं'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () {
            if (ref.read(isAuthenticatedProvider)) {
              ref.read(isAppOverlayLockedProvider.notifier).state = true;
            }
          },
        ),
      ],
    );
  }
}

// ── HELPER WIDGETS ───────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
        child: Text(text,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.textSecondary,
                letterSpacing: 0.5)),
      );
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _SettingTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: AppTheme.primary),
        title: Text(label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        subtitle: Text(value,
            style:
                const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
        trailing:
            const Icon(Icons.edit_rounded, size: 18, color: AppTheme.textHint),
        onTap: onTap,
      );
}
