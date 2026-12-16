import 'age_group.dart';

/// How the parent wants notifications delivered.
enum DeliveryMode {
  /// As soon as the app is put in the background.
  afterLeaving,

  /// At a time of day the parent chose (while the app is in the background).
  atTime,
}

/// Notification preferences. Off until a parent switches them on.
class NotificationSettings {
  const NotificationSettings({
    this.enabled = false,
    this.quietEnabled = true,
    this.quietStartMinutes = 21 * 60,
    this.quietEndMinutes = 8 * 60,
    this.deliveryMode = DeliveryMode.afterLeaving,
    this.deliveryMinutes = 19 * 60,
  });

  final bool enabled;

  /// Quiet hours: nothing is delivered between start and end (minutes of the
  /// day; the range may wrap around midnight).
  final bool quietEnabled;
  final int quietStartMinutes;
  final int quietEndMinutes;
  final DeliveryMode deliveryMode;

  /// Time of day (minutes) used with [DeliveryMode.atTime].
  final int deliveryMinutes;

  NotificationSettings copyWith({
    bool? enabled,
    bool? quietEnabled,
    int? quietStartMinutes,
    int? quietEndMinutes,
    DeliveryMode? deliveryMode,
    int? deliveryMinutes,
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      quietEnabled: quietEnabled ?? this.quietEnabled,
      quietStartMinutes: quietStartMinutes ?? this.quietStartMinutes,
      quietEndMinutes: quietEndMinutes ?? this.quietEndMinutes,
      deliveryMode: deliveryMode ?? this.deliveryMode,
      deliveryMinutes: deliveryMinutes ?? this.deliveryMinutes,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'enabled': enabled,
    'quietEnabled': quietEnabled,
    'quietStart': quietStartMinutes,
    'quietEnd': quietEndMinutes,
    'mode': deliveryMode.name,
    'deliveryAt': deliveryMinutes,
  };

  factory NotificationSettings.fromJson(Map<String, Object?> json) {
    const NotificationSettings defaults = NotificationSettings();
    int minutes(Object? value, int fallback) =>
        value is int && value >= 0 && value < 24 * 60 ? value : fallback;
    return NotificationSettings(
      enabled: json['enabled'] == true,
      quietEnabled: json['quietEnabled'] is bool
          ? json['quietEnabled']! as bool
          : defaults.quietEnabled,
      quietStartMinutes: minutes(
        json['quietStart'],
        defaults.quietStartMinutes,
      ),
      quietEndMinutes: minutes(json['quietEnd'], defaults.quietEndMinutes),
      deliveryMode: DeliveryMode.values.firstWhere(
        (DeliveryMode m) => m.name == json['mode'],
        orElse: () => defaults.deliveryMode,
      ),
      deliveryMinutes: minutes(json['deliveryAt'], defaults.deliveryMinutes),
    );
  }
}

/// Everything a parent can set. Stored on the device only.
class AppSettings {
  const AppSettings({
    this.ageGroup = AgeGroup.threeToFour,
    this.speechVolume = 1,
    this.songVolume = 1,
    this.ambienceVolume = 1,
    this.reduceMotion = false,
    this.notifications = const NotificationSettings(),
  });

  final AgeGroup ageGroup;

  /// Volumes are 0..1: Lila's speech, songs and recordings, and the ambient
  /// sounds with the small effects.
  final double speechVolume;
  final double songVolume;
  final double ambienceVolume;

  /// Reduce motion on top of the system setting.
  final bool reduceMotion;
  final NotificationSettings notifications;

  AppSettings copyWith({
    AgeGroup? ageGroup,
    double? speechVolume,
    double? songVolume,
    double? ambienceVolume,
    bool? reduceMotion,
    NotificationSettings? notifications,
  }) {
    return AppSettings(
      ageGroup: ageGroup ?? this.ageGroup,
      speechVolume: speechVolume ?? this.speechVolume,
      songVolume: songVolume ?? this.songVolume,
      ambienceVolume: ambienceVolume ?? this.ambienceVolume,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      notifications: notifications ?? this.notifications,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'age': ageGroup.name,
    'speech': speechVolume,
    'songs': songVolume,
    'ambience': ambienceVolume,
    'reduceMotion': reduceMotion,
    'notifications': notifications.toJson(),
  };

  factory AppSettings.fromJson(Map<String, Object?> json) {
    double volume(Object? value) =>
        value is num ? value.toDouble().clamp(0.0, 1.0) : 1;
    final Object? notes = json['notifications'];
    return AppSettings(
      ageGroup: AgeGroup.values.firstWhere(
        (AgeGroup a) => a.name == json['age'],
        orElse: () => AgeGroup.threeToFour,
      ),
      speechVolume: volume(json['speech']),
      songVolume: volume(json['songs']),
      ambienceVolume: volume(json['ambience']),
      reduceMotion: json['reduceMotion'] == true,
      notifications: notes is Map
          ? NotificationSettings.fromJson(notes.cast<String, Object?>())
          : const NotificationSettings(),
    );
  }
}
