/// The four worlds of the map. All are open from the start; there are no
/// levels, locks, points or timers.
enum StoryWorld {
  discoverBeauty('Güzellikleri Keşfet'),
  kindness('İyilik ve Arkadaşlık'),
  dailyBeauties('Günlük Güzellikler'),
  prayerGarden('Dua ve Namaz Bahçesi');

  const StoryWorld(this.title);

  /// Spoken and screen-reader name; the interface itself shows no text.
  final String title;
}

/// Everyone who speaks in the stories. Each has their own voice pitch so that
/// the single text-to-speech voice still tells the characters apart.
enum Speaker {
  lila(pitch: 1.15),
  mina(pitch: 1.35),
  efe(pitch: 0.95),
  can(pitch: 0.9);

  const Speaker({required this.pitch});

  final double pitch;
}

/// Every story a child can play, and thereby every memory that can appear on
/// the map.
enum StoryId {
  seedAndFlower(StoryWorld.discoverBeauty, 'Tohum ve Çiçek'),
  kite(StoryWorld.kindness, 'Uçurtma'),
  picnic(StoryWorld.dailyBeauties, 'Piknik'),
  ball(StoryWorld.kindness, 'Parkta Top Oyunu'),
  ezan(StoryWorld.prayerGarden, 'Ezanı Dinleyelim'),
  ablution(StoryWorld.prayerGarden, 'Abdest Almayı Öğrenelim'),
  prayer(StoryWorld.prayerGarden, 'Lila Namaz Kılıyor');

  const StoryId(this.world, this.title);

  final StoryWorld world;

  /// Screen-reader name.
  final String title;

  /// Whether the story is a portrait film that fills the whole screen.
  bool get isCinematic => this == StoryId.seedAndFlower || hasSoundtrack;

  /// Whether the story is a film that speaks and sounds by itself.
  bool get hasSoundtrack => this == StoryId.picnic || this == StoryId.ball;

  /// The story the end of this one invites to, if its film asks for it.
  StoryId? get following => this == StoryId.picnic ? StoryId.ezan : null;
}
