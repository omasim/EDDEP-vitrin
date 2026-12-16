/// A sentence Lila says, followed by a silent pause.
class NarrationLine {
  const NarrationLine(this.text, {this.pauseAfter = Duration.zero});

  final String text;
  final Duration pauseAfter;
}

/// What Lila says in the scene, in order.
abstract final class AwakeningScript {
  static const String languageTag = 'tr-TR';

  static const List<NarrationLine> greeting = <NarrationLine>[
    NarrationLine('Merhaba...', pauseAfter: Duration(seconds: 2)),
    NarrationLine('Ben Lila.', pauseAfter: Duration(seconds: 2)),
    NarrationLine('Bugün birlikte yeni güzellikler keşfedeceğiz.'),
  ];

  static const NarrationLine flowerPrompt = NarrationLine(
    'Çiçeğe dokunur musun?',
  );
}
