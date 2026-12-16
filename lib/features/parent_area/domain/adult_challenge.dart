import 'dart:math';

/// The question that keeps young children out of the parent area: a
/// multiplication a child of preschool age cannot read or solve, with four
/// possible answers.
class AdultChallenge {
  const AdultChallenge({
    required this.left,
    required this.right,
    required this.options,
  });

  final int left;
  final int right;

  /// Four different answers in random order; exactly one is right.
  final List<int> options;

  int get answer => left * right;

  bool isCorrect(int choice) => choice == answer;

  /// A fresh question. Factors are 6–9 so the answers are not guessable
  /// from a child's counting.
  factory AdultChallenge.generate(Random random) {
    final int a = 6 + random.nextInt(4);
    final int b = 6 + random.nextInt(4);
    final int answer = a * b;
    final Set<int> options = <int>{answer};
    while (options.length < 4) {
      final int wrong = switch (random.nextInt(4)) {
        0 => answer + 1 + random.nextInt(9),
        1 => answer - 1 - random.nextInt(9),
        2 => (a + 1) * b,
        _ => a * (b - 1),
      };
      if (wrong > 0 && wrong != answer) options.add(wrong);
    }
    return AdultChallenge(
      left: a,
      right: b,
      options: options.toList()..shuffle(random),
    );
  }
}
