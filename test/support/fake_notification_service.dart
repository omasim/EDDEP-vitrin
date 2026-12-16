import 'package:eddep/features/parent_area/domain/notification_content.dart';
import 'package:eddep/features/parent_area/domain/services/local_notification_service.dart';

/// Records what would have been shown on the device.
class FakeNotificationService implements LocalNotificationService {
  FakeNotificationService({this.grantsPermission = true});

  final bool grantsPermission;

  int permissionRequests = 0;
  final List<NotificationContent> shown = <NotificationContent>[];
  final List<(DateTime, NotificationContent)> scheduled =
      <(DateTime, NotificationContent)>[];
  int cancels = 0;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grantsPermission;
  }

  @override
  Future<void> showNow(NotificationContent content) async => shown.add(content);

  @override
  Future<void> schedule(DateTime at, NotificationContent content) async =>
      scheduled.add((at, content));

  @override
  Future<void> cancelScheduled() async {
    cancels++;
    scheduled.clear();
  }
}
