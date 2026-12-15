// lib/services/upi_share_service.dart
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'biometric_auth_service.dart';

class UpiOcrResult {
  final String fullText;
  final List<String> lines;

  const UpiOcrResult({
    required this.fullText,
    required this.lines,
  });
}

/// Bridges Android Share Intent (ACTION_SEND), Gallery Picker, and offline ML Kit OCR.
class UpiShareService {
  static const MethodChannel _channel =
      MethodChannel('com.agriledger/upi_share');
  static const String autoSavePrefKey = 'upi_screenshot_auto_save';
  static const String defaultSenderNameKey = 'upi_default_sender_name';

  final BiometricLockGuard? _lockGuard;
  final StreamController<String> _sharedImageController =
      StreamController<String>.broadcast();
  bool _initialized = false;

  UpiShareService({BiometricLockGuard? lockGuard}) : _lockGuard = lockGuard;

  Stream<String> get onSharedImagePath => _sharedImageController.stream;

  void initialize() {
    if (_initialized) return;
    _initialized = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onSharedImageAvailable') {
        final path = await consumePendingSharedImage();
        if (path != null && path.isNotEmpty) {
          _sharedImageController.add(path);
        }
      }
    });
  }

  Future<String?> consumePendingSharedImage() async {
    try {
      final path =
          await _channel.invokeMethod<String>('consumePendingSharedImage');
      if (path == null || path.isEmpty) return null;
      return path;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<String?> pickScreenshotFromGallery() async {
    try {
      Future<String?> invoke() => _channel.invokeMethod<String>('pickImage');
      return _lockGuard != null
          ? await _lockGuard.runWithoutRelock(invoke)
          : await invoke();
    } on MissingPluginException {
      return null;
    }
  }

  Future<UpiOcrResult> extractTextFromImage(String imagePath) async {
    final result = await _channel.invokeMapMethod<String, dynamic>(
      'extractTextFromImage',
      {'path': imagePath},
    );
    if (result == null) {
      return const UpiOcrResult(fullText: '', lines: []);
    }
    final fullText = (result['fullText'] as String?) ?? '';
    final rawLines = (result['lines'] as List<dynamic>?) ?? const [];
    final lines = rawLines.map((e) => e.toString()).toList();
    return UpiOcrResult(fullText: fullText, lines: lines);
  }

  Future<bool> isAutoSaveEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(autoSavePrefKey) ?? true;
  }

  Future<void> setAutoSaveEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(autoSavePrefKey, value);
  }

  Future<String> getDefaultSenderName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(defaultSenderNameKey) ?? '';
  }

  Future<void> setDefaultSenderName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(defaultSenderNameKey, name.trim());
  }

  void dispose() {
    _sharedImageController.close();
  }
}

final upiShareServiceProvider = Provider<UpiShareService>((ref) {
  final lockGuard = ref.watch(appLockGuardProvider);
  final service = UpiShareService(lockGuard: lockGuard)..initialize();
  ref.onDispose(service.dispose);
  return service;
});
