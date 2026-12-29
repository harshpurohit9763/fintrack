import 'package:flutter/services.dart';

import '../core/constants/app_constants.dart';

/// Every call into Android goes through here. Files are only ever ones the
/// user picks in the system picker.
class PlatformService {
  static const _ch = MethodChannel(AppConstants.channel);
  void Function(double)? _onCopy;
  void Function()? onLateResult;
  void Function()? onShortcut;

  PlatformService() {
    _ch.setMethodCallHandler((c) async {
      if (c.method == 'copyProgress') _onCopy?.call((c.arguments as num).toDouble());
      if (c.method == 'lateResult') onLateResult?.call();
      if (c.method == 'shortcut') onShortcut?.call();
    });
  }

  Future<bool> supportsAi() async => await _ch.invokeMethod<bool>('supportsAi') ?? false;

  /// Path of the model if it is on the phone, else null.
  Future<String?> modelPath() =>
      _ch.invokeMethod('modelPath', {'name': AppConstants.modelFile});

  /// File name of the model the user picked.
  Future<String?> modelName() => _ch.invokeMethod('modelName');

  Future<bool> importModel(void Function(double) onProgress) async {
    _onCopy = onProgress;
    try {
      return await _ch.invokeMethod<bool>('importModel', {'name': AppConstants.modelFile}) ??
          false;
    } finally {
      _onCopy = null;
    }
  }

  Future<void> deleteModel() => _ch.invokeMethod('deleteModel', {'name': AppConstants.modelFile});

  Future<bool> saveFile(String name, String mime, Uint8List bytes) async =>
      await _ch.invokeMethod<bool>('saveFile', {'name': name, 'mime': mime, 'bytes': bytes}) ??
      false;

  /// How a picker ended if Android closed the app while it was open:
  /// `saved`, `failed`, `retry`, or null.
  Future<String?> takeLateResult() => _ch.invokeMethod('takeLateResult');

  /// `expense` or `income` when the app was opened from a home-screen shortcut.
  Future<String?> takeShortcut() => _ch.invokeMethod('takeShortcut');

  /// Opens the phone's own email app with a draft. Nothing is sent from here.
  Future<bool> email(String to, String subject, String body) async =>
      await _ch.invokeMethod<bool>('email', {'to': to, 'subject': subject, 'body': body}) ?? false;

  /// Google Play's page for managing subscriptions.
  Future<bool> manageSubscription() async =>
      await _ch.invokeMethod<bool>('manageSubscription') ?? false;

  Future<String> version() async => await _ch.invokeMethod<String>('version') ?? '';

  Future<Uint8List?> openFile() => _ch.invokeMethod('openFile');

  Future<void> setPrivateScreen(bool on) => _ch.invokeMethod('setPrivateScreen', {'on': on});

  /// The three below are for the pop-up form only.
  Future<void> undim() => _ch.invokeMethod('undim');
  Future<void> close() => _ch.invokeMethod('close');
  Future<void> openApp() => _ch.invokeMethod('openApp');
}
