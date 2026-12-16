import 'dart:ui';

/// The single opening film (`assets/videos/opening/opening_film.mp4`): dawn,
/// Lila greets the child and invites the touch, then, after the touch, she
/// jumps for joy, a butterfly flies out of the flower, she follows it through
/// the forest, and the forest opens onto the floating islands, ending on the
/// map picture. One continuous film with its own sound; the app only pauses it
/// at the invitation and resumes it on the touch, without any seek.
///
/// The times below must be set from the delivered film.
abstract final class OpeningFilmMoments {
  /// The film rests here, after "Çiçeğe dokunur musun?", Lila reaching
  /// towards the glowing flower, until the child touches the flower.
  static const Duration inviteAt = Duration(milliseconds: 14875);

  /// Plays to the very end (the last frame is the map picture).
  static const Duration playToEnd = Duration(minutes: 5);

  /// Where the big flower is on the resting frame (fractions of the frame).
  static const Offset flowerCentre = Offset(0.77, 0.6);
  static const Rect flowerTapArea = Rect.fromLTRB(0.45, 0.45, 1.0, 0.85);
}
