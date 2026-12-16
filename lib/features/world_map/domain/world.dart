/// The three worlds a child can travel to from the map.
enum World {
  /// Allah'ın Güzel Dünyası – flowers, butterflies and birds.
  natureWorld('Allah’ın Güzel Dünyası'),

  /// Güzel Davranışlar Dünyası – children helping each other.
  kindnessWorld('Güzel Davranışlar Dünyası'),

  /// Dua Bahçesi – a starry, peaceful garden.
  prayerGarden('Dua Bahçesi');

  const World(this.title);

  /// Spoken and screen-reader name. Never shown as visible text: the child
  /// interface relies on pictures.
  final String title;
}
