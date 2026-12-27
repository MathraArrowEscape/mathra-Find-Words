import 'package:flutter/services.dart';

/// Small bridge to MainActivity.kt (version, photo picker, APK install).
abstract final class Native {
  static const _channel = MethodChannel('mathra/native');

  static Future<String> versionName() async =>
      await _channel.invokeMethod<String>('versionName') ?? '0.0.0';

  static Future<String> cacheDir() async =>
      (await _channel.invokeMethod<String>('cacheDir'))!;

  /// Returns the path of a private copy of the chosen photo, or null.
  static Future<String?> pickImage() => _channel.invokeMethod<String>('pickImage');

  static Future<void> deleteImages() => _channel.invokeMethod('deleteImages');

  /// Returns false when the user still has to allow "install unknown apps".
  static Future<bool> installApk(String path) async =>
      await _channel.invokeMethod<bool>('installApk', {'path': path}) ?? false;
}
