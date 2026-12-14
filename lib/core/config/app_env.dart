import 'dart:convert';

import 'package:flutter/services.dart';

/// Compile-time `--dart-define` values, with debug fallback from [assets/config/app_env.json].
abstract final class AppEnv {
  static Map<String, String>? _asset;

  static Future<void> ensureLoaded() async {
    if (_asset != null) {
      return;
    }
    try {
      final raw = await rootBundle.loadString('assets/config/app_env.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _asset = decoded.map(
        (key, value) => MapEntry(key, value?.toString() ?? ''),
      );
    } catch (_) {
      _asset = {};
    }
  }

  static String resolve(String key, {String defaultValue = ''}) {
    final fromDefine = String.fromEnvironment(key, defaultValue: '');
    if (fromDefine.isNotEmpty) {
      return fromDefine;
    }
    return _asset?[key] ?? defaultValue;
  }
}