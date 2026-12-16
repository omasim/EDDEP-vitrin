/// Activities offered in "Allah'ın Güzel Dünyası".
///
/// Only the selection flow exists so far; the activities' inner experiences
/// are still to be built.
enum NatureActivity {
  flowerDiscovery(
    title: 'Çiçek Keşfi',
    introduction: 'Çiçek Keşfi. Birlikte çiçeklere yakından bakalım.',
  ),
  butterflyGame(
    title: 'Kelebek Oyunu',
    introduction: 'Kelebek Oyunu. Kelebekler seni çağırıyor.',
  ),
  treeStory(
    title: 'Ağaç Hikâyesi',
    introduction: 'Ağaç Hikâyesi. Büyük bir ağacın hikâyesini dinleyelim.',
  ),
  birdSounds(
    title: 'Kuş Sesleri',
    introduction: 'Kuş Sesleri. Kuşlar ne söylüyor, dinleyelim.',
  ),
  sunAndRain(
    title: 'Güneş ve Yağmur',
    introduction: 'Güneş ve Yağmur. Güneşi ve yağmuru birlikte keşfedelim.',
  );

  const NatureActivity({required this.title, required this.introduction});

  /// Screen-reader name. Cards show pictures, not text.
  final String title;

  /// What Lila says when the card is chosen.
  final String introduction;
}
