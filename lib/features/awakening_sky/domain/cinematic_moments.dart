/// Key moments of the filmed opening (`assets/video/awakening_sky.mp4`, 10 s).
abstract final class CinematicMoments {
  /// The film plays up to this frame (Lila holds out her hand towards the
  /// flower) and then holds it while she speaks.
  static const Duration hold = Duration(milliseconds: 8850);

  /// The awakening film hands over to the talking film here: Lila stands
  /// facing the child with her hands down, as the talking film begins.
  static const Duration handover = Duration(milliseconds: 6300);

  /// The talking film (`opening_talk.mp4`, 10 s) says "Bugün birlikte" twice;
  /// the first, unfinished one (2.8–3.5 s) is cut out. Both cut points lie in
  /// silence (after "Ben Lila." and just before the second "Bugün", which
  /// starts at 3.7 s), so the player has time to start after the jump without
  /// clipping a word.
  static const Duration talkCutFrom = Duration(milliseconds: 2600);
  static const Duration talkCutTo = Duration(milliseconds: 3450);

  /// Where the talking film rests: Lila reaches towards the glowing flower.
  static const Duration talkEnd = Duration(milliseconds: 9990);

  /// End of the film: the flower glows and Lila closes her eyes and smiles.
  /// This clip is the answer to a touch on the flower.
  static const Duration reactionEnd = Duration(milliseconds: 10000);

  /// Length of the warm light that carries the opening into the journey.
  static const Duration exitLight = Duration(milliseconds: 600);
}
