import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_config.dart';

/// مصدر الحقيقة الوحيد لإعدادات التطبيق — تستمع له الواجهات وتتحدث تلقائياً.
final ValueNotifier<AppConfig> appConfig =
    ValueNotifier<AppConfig>(AppConfig.initial());

class ConfigService {
  static const String _key = 'app_config_v1';

  static Future<void> loadIntoState() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    try {
      appConfig.value = AppConfig.fromJson(jsonDecode(raw));
    } catch (_) {}
  }

  static Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(appConfig.value.toJson()));
  }

  /// تعديل الإعدادات وإعلام الواجهات + الحفظ.
  static Future<void> update(void Function(AppConfig c) change) async {
    final c = appConfig.value.clone();
    change(c);
    appConfig.value = c;
    await save();
  }
}
