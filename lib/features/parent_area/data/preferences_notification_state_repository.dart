import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/notification_state.dart';
import '../domain/notification_state_repository.dart';

/// Stores the notification state in the platform's preference store.
class PreferencesNotificationStateRepository
    implements NotificationStateRepository {
  PreferencesNotificationStateRepository(this._preferences);

  static const String _key = 'notification_state_v1';

  final SharedPreferences _preferences;

  @override
  NotificationState load() {
    final String? raw = _preferences.getString(_key);
    if (raw == null) return const NotificationState();
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map) {
        return NotificationState.fromJson(decoded.cast<String, Object?>());
      }
    } catch (_) {
      // Damaged data starts fresh.
    }
    return const NotificationState();
  }

  @override
  Future<void> save(NotificationState state) async {
    try {
      await _preferences.setString(_key, jsonEncode(state.toJson()));
    } catch (_) {
      // A full or unavailable store must not break the app.
    }
  }
}

/// Keeps the state for the current run only.
class InMemoryNotificationStateRepository
    implements NotificationStateRepository {
  InMemoryNotificationStateRepository([
    NotificationState initial = const NotificationState(),
  ]) : _state = initial;

  NotificationState _state;

  @override
  NotificationState load() => _state;

  @override
  Future<void> save(NotificationState state) async => _state = state;
}
