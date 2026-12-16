import '../../../core/settings/app_settings.dart';
import 'notification_content.dart';
import 'notification_state.dart';
import '../../story_world/domain/story_world.dart';

/// A notification ready to be delivered at [deliverAt].
class NotificationPlan {
  const NotificationPlan({
    required this.deliverAt,
    required this.content,
    required this.covers,
  });

  final DateTime deliverAt;
  final NotificationContent content;

  /// How many pending finished stories this notification reports.
  final int covers;
}

/// Decides when the one notification of a day goes out. Pure logic, no
/// platform code.
///
/// Rules:
/// * nothing unless a parent switched notifications on;
/// * at most one notification per calendar day, so stories finished in the
///   same stretch are reported together in one summary;
/// * never during quiet hours: delivery moves to their end;
/// * with "at a time", never before that time of day.
abstract final class NotificationPlanner {
  static NotificationPlan? plan({
    required DateTime now,
    required NotificationSettings settings,
    required NotificationState state,
    required Map<StoryId, int> totalsByStory,
  }) {
    if (!settings.enabled || state.pending.isEmpty) return null;

    DateTime at = now;
    final DateTime? last = state.lastDelivered;
    if (last != null && _sameDay(last, now)) {
      // Already told the parents today: the next one waits for tomorrow.
      at = DateTime(now.year, now.month, now.day + 1);
    }
    if (settings.deliveryMode == DeliveryMode.atTime) {
      DateTime wanted = _at(at, settings.deliveryMinutes);
      if (wanted.isBefore(at)) {
        wanted = _at(_nextDay(at), settings.deliveryMinutes);
      }
      at = wanted;
    }
    at = _outsideQuietHours(at, settings);

    return NotificationPlan(
      deliverAt: at,
      content: NotificationTexts.forCompletions(
        state.pending,
        totalsByStory: totalsByStory,
      ),
      covers: state.pending.length,
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime _at(DateTime day, int minutes) =>
      DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);

  static DateTime _nextDay(DateTime day) =>
      DateTime(day.year, day.month, day.day + 1);

  /// Moves [time] out of the quiet hours (to their end) if it falls inside.
  static DateTime _outsideQuietHours(DateTime time, NotificationSettings s) {
    if (!s.quietEnabled || s.quietStartMinutes == s.quietEndMinutes) {
      return time;
    }
    final int minute = time.hour * 60 + time.minute;
    final int start = s.quietStartMinutes;
    final int end = s.quietEndMinutes;
    if (start < end) {
      // Same-day range, for example 13:00 – 15:00.
      return minute >= start && minute < end ? _at(time, end) : time;
    }
    // Range across midnight, for example 21:00 – 08:00.
    if (minute >= start) return _at(_nextDay(time), end);
    if (minute < end) return _at(time, end);
    return time;
  }
}
