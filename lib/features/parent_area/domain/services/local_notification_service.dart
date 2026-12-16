import '../notification_content.dart';

/// Shows notifications on this device. Nothing is sent anywhere else: there is
/// no account, no server and no other phone.
abstract interface class LocalNotificationService {
  /// Asks the system for permission to show notifications. Called only from
  /// the parent area, after the parent agreed. Returns whether it was granted.
  Future<bool> requestPermission();

  /// Shows [content] right now.
  Future<void> showNow(NotificationContent content);

  /// Hands [content] to the system to be shown at [at].
  Future<void> schedule(DateTime at, NotificationContent content);

  /// Withdraws a notification that was scheduled but not shown yet.
  Future<void> cancelScheduled();
}
