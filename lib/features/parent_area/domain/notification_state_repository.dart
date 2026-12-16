import 'notification_state.dart';

/// Keeps the notification state on the device.
abstract interface class NotificationStateRepository {
  NotificationState load();

  Future<void> save(NotificationState state);
}
