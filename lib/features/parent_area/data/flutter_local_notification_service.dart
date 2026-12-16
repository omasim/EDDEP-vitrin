import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../domain/notification_content.dart';
import '../domain/services/local_notification_service.dart';

/// [LocalNotificationService] built on `flutter_local_notifications`.
///
/// The plugin is prepared lazily, the first time the parent switches
/// notifications on (or one has to be shown), so nothing is requested or
/// registered when the app starts. iOS/macOS permissions are never asked for
/// at initialisation; only [requestPermission] asks.
class FlutterLocalNotificationService implements LocalNotificationService {
  FlutterLocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int _notificationId = 7001;
  static const String _channelId = 'story_news';
  static const String _channelName = 'Hikâye haberleri';

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription:
          'Tamamlanan hikâyeler hakkında günde en fazla bir haber',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
  );

  final FlutterLocalNotificationsPlugin _plugin;
  Future<bool>? _ready;

  Future<bool> _prepare() {
    return _ready ??= () async {
      try {
        tz_data.initializeTimeZones();
        await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher'),
            iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
            macOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
            windows: WindowsInitializationSettings(
              appName: 'EDDEP',
              appUserModelId: 'com.eddep.app',
              guid: '7b3f6b1e-4a58-4e0b-9d2a-5c1f0e8d2a11',
            ),
          ),
        );
        return true;
      } catch (_) {
        // A platform without notification support simply shows none.
        return false;
      }
    }();
  }

  @override
  Future<bool> requestPermission() async {
    if (!await _prepare()) return false;
    try {
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          return await _plugin
                  .resolvePlatformSpecificImplementation<
                    AndroidFlutterLocalNotificationsPlugin
                  >()
                  ?.requestNotificationsPermission() ??
              false;
        case TargetPlatform.iOS:
          return await _plugin
                  .resolvePlatformSpecificImplementation<
                    IOSFlutterLocalNotificationsPlugin
                  >()
                  ?.requestPermissions(alert: true, sound: true) ??
              false;
        case TargetPlatform.macOS:
          return await _plugin
                  .resolvePlatformSpecificImplementation<
                    MacOSFlutterLocalNotificationsPlugin
                  >()
                  ?.requestPermissions(alert: true, sound: true) ??
              false;
        case TargetPlatform.windows:
        case TargetPlatform.linux:
        case TargetPlatform.fuchsia:
          // These platforms have no permission prompt.
          return true;
      }
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> showNow(NotificationContent content) async {
    if (!await _prepare()) return;
    try {
      await _plugin.show(
        id: _notificationId,
        title: content.title,
        body: content.body,
        notificationDetails: _details,
      );
    } catch (_) {
      // Best effort.
    }
  }

  @override
  Future<void> schedule(DateTime at, NotificationContent content) async {
    if (!await _prepare()) return;
    try {
      // UTC keeps the moment exact without needing the device's zone name.
      await _plugin.zonedSchedule(
        id: _notificationId,
        title: content.title,
        body: content.body,
        scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      // Best effort.
    }
  }

  @override
  Future<void> cancelScheduled() async {
    if (!await _prepare()) return;
    try {
      await _plugin.cancel(id: _notificationId);
    } catch (_) {
      // Best effort.
    }
  }
}
