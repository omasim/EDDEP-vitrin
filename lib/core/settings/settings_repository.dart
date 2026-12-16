import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'app_settings.dart';

/// Stores the parents' settings on the device.
abstract interface class SettingsRepository {
  /// Reads the saved settings (defaults when nothing was saved).
  AppSettings load();

  Future<void> save(AppSettings settings);
}

/// Keeps settings in the platform's preference store. Nothing leaves the
/// device.
class PreferencesSettingsRepository implements SettingsRepository {
  PreferencesSettingsRepository(this._preferences);

  static const String _key = 'app_settings_v1';

  final SharedPreferences _preferences;

  @override
  AppSettings load() {
    final String? raw = _preferences.getString(_key);
    if (raw == null) return const AppSettings();
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map) {
        return AppSettings.fromJson(decoded.cast<String, Object?>());
      }
    } catch (_) {
      // Damaged data falls back to the defaults.
    }
    return const AppSettings();
  }

  @override
  Future<void> save(AppSettings settings) async {
    try {
      await _preferences.setString(_key, jsonEncode(settings.toJson()));
    } catch (_) {
      // A full or unavailable store must not break the app.
    }
  }
}

/// Keeps settings for the current run only (the default, and used in tests).
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([AppSettings initial = const AppSettings()])
    : _settings = initial;

  AppSettings _settings;

  @override
  AppSettings load() => _settings;

  @override
  Future<void> save(AppSettings settings) async => _settings = settings;
}
