/// The age group of the child. It sets how patient and how direct the stories
/// are with hints and questions.
enum AgeGroup {
  /// 3–4 years: hints come sooner and say directly where to touch.
  threeToFour(
    hintAfter: Duration(seconds: 7),
    autoAfter: Duration(seconds: 15),
    asksQuestionFirst: false,
  ),

  /// 5–6 years: the child gets more time; the first hint is a gentle question
  /// ("Sence hangisi?") and only later comes the direct hint.
  fiveToSix(
    hintAfter: Duration(seconds: 11),
    autoAfter: Duration(seconds: 24),
    asksQuestionFirst: true,
  );

  const AgeGroup({
    required this.hintAfter,
    required this.autoAfter,
    required this.asksQuestionFirst,
  });

  /// How long a story waits for a touch before the right picture glows.
  final Duration hintAfter;

  /// How long it waits before Lila continues on the child's behalf.
  final Duration autoAfter;

  /// Whether the first hint is a question instead of a direct pointer.
  final bool asksQuestionFirst;

  /// After a question hint, how long until the direct hint follows.
  static const Duration questionToDirect = Duration(seconds: 5);
}
