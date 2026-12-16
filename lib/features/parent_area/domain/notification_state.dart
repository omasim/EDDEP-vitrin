import '../../story_world/domain/story_completion.dart';

/// What the notification system remembers between runs: finished stories that
/// have not been reported yet, when the last notification went out, and a
/// notification that was handed to the system for a later time.
class NotificationState {
  const NotificationState({
    this.pending = const <StoryCompletion>[],
    this.lastDelivered,
    this.armedFor,
    this.armedCount = 0,
  });

  /// Finished stories waiting to be reported, oldest first.
  final List<StoryCompletion> pending;

  /// When the last notification was delivered.
  final DateTime? lastDelivered;

  /// When a scheduled notification is due, if one is armed.
  final DateTime? armedFor;

  /// How many of [pending] the armed notification reports.
  final int armedCount;

  NotificationState copyWith({
    List<StoryCompletion>? pending,
    DateTime? lastDelivered,
    DateTime? armedFor,
    bool clearArmed = false,
    int? armedCount,
  }) {
    return NotificationState(
      pending: pending ?? this.pending,
      lastDelivered: lastDelivered ?? this.lastDelivered,
      armedFor: clearArmed ? null : armedFor ?? this.armedFor,
      armedCount: clearArmed ? 0 : armedCount ?? this.armedCount,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'pending': <Object?>[for (final StoryCompletion c in pending) c.toJson()],
    'last': lastDelivered?.toIso8601String(),
    'armedFor': armedFor?.toIso8601String(),
    'armedCount': armedCount,
  };

  factory NotificationState.fromJson(Map<String, Object?> json) {
    final Object? list = json['pending'];
    DateTime? time(Object? v) => v is String ? DateTime.tryParse(v) : null;
    return NotificationState(
      pending: list is List
          ? <StoryCompletion>[
              for (final Object? item in list)
                if (StoryCompletion.fromJson(item) case final StoryCompletion c)
                  c,
            ]
          : const <StoryCompletion>[],
      lastDelivered: time(json['last']),
      armedFor: time(json['armedFor']),
      armedCount: json['armedCount'] is int ? json['armedCount']! as int : 0,
    );
  }
}
