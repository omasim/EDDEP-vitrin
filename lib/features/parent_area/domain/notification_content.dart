import '../../story_world/domain/story_completion.dart';
import '../../story_world/domain/story_world.dart';

/// What a notification says.
class NotificationContent {
  const NotificationContent({required this.title, required this.body});

  final String title;
  final String body;
}

/// Writes the parents' notifications about finished stories.
///
/// Style rules, so the messages stay kind and honest:
/// * warm and lightly cheerful; the humour comes from the characters and
///   objects (the basket, the apple, the kite team), never from Bismillah,
///   Elhamdülillah, the call to prayer, prayer or dua;
/// * finishing a story is not proof that a child learned or did something, so
///   the texts say "we explored", "we talked about";
/// * no guilt, pressure or duty: only an invitation to talk and set an
///   example together;
/// * no name or personal data of the child.
abstract final class NotificationTexts {
  static const String title = 'Lila’dan haber';

  static NotificationContent forCompletions(
    List<StoryCompletion> completions, {
    required Map<StoryId, int> totalsByStory,
  }) {
    final List<StoryId> distinct = <StoryId>[
      for (final StoryId id in StoryId.values)
        if (completions.any((StoryCompletion c) => c.story == id)) id,
    ];
    if (distinct.isEmpty) {
      return const NotificationContent(title: title, body: '');
    }
    if (distinct.length == 1) {
      return NotificationContent(
        title: title,
        body: _single(distinct.single, totalsByStory[distinct.single] ?? 1),
      );
    }
    return NotificationContent(title: title, body: _summary(distinct));
  }

  static String _single(StoryId story, int totalTimes) {
    switch (story) {
      case StoryId.picnic:
        // The picnic has two sides; the message alternates between them.
        return totalTimes.isOdd ? picnicBismillah : picnicElhamdulillah;
      case StoryId.kite:
        return kite;
      case StoryId.ball:
        return ball;
      case StoryId.seedAndFlower:
        return seed;
      case StoryId.ablution:
        return ablution;
      case StoryId.ezan:
        return ezan;
      case StoryId.prayer:
        return prayer;
    }
  }

  static String _summary(List<StoryId> stories) {
    final List<String> topics = <String>[
      for (final StoryId s in stories) _topic(s),
    ];
    final String list = topics.length == 2
        ? '${topics[0]} ve ${topics[1]}'
        : '${topics.sublist(0, topics.length - 1).join(', ')} ve ${topics.last}';
    return '📖 Bugün EDDEP’te ${stories.length} hikâye tamamlandı: $list. '
        'İsterseniz akşam içlerinden birini birlikte konuşabilirsiniz.';
  }

  static String _topic(StoryId story) => switch (story) {
    StoryId.seedAndFlower => 'tohum ve çiçek',
    StoryId.kite => 'uçurtma',
    StoryId.picnic => 'piknik sofrası',
    StoryId.ball => 'parkta top oyunu',
    StoryId.ezan => 'ezanı dinlemek',
    StoryId.ablution => 'abdest',
    StoryId.prayer => 'huzurlu bir namaz anı',
  };

  static const String picnicBismillah =
      '🍎 Lila’dan sofra haberi! Bugün yemekten önce Bismillah demeyi konuştuk. '
      'Elma da sepette ‘Ben hazırım!’ diye bekliyordu. '
      'Akşam sofrada birlikte hatırlamaya ne dersiniz?';

  static const String picnicElhamdulillah =
      '🧺 Piknik sepeti raporu: Bugün sofrayı paylaşmayı ve nimetler için '
      'Elhamdülillah demeyi konuştuk. Sepet, ‘Her şey yerli yerinde!’ diye çok mutlu.';

  static const String kite =
      '🪁 Uçurtma ekibi görevdeydi! Bugün arkadaşlara yardım etmeyi keşfettik. '
      'Evde minik bir iyilik için kimin fikri var acaba?';

  static const String ball =
      '⚽ Parktan haber! Bugün hikâyede sırayla oynamayı ve yeni bir arkadaşı '
      'oyuna davet etmeyi konuştuk. Renkli toplar da sepette dinleniyor. '
      'Evde bir sıra oyunu oynamaya ne dersiniz?';

  static const String seed =
      '🌱 Minik tohum büyüdü! Bugün Lila’yla doğadaki güzellikleri ve Allah’ın '
      'yarattığı düzeni fark ettik. Birlikte bir çiçek veya kuş gözlemlemek ister misiniz?';

  static const String ablution =
      '💧 Damla’dan küçük haber: Bugün Lila ve Mina’yla abdestteki vücut '
      'bölümlerini keşfettik. İsterseniz bir yetişkin eşliğinde sırayı evde tekrar edebilirsiniz.';

  // The call to prayer and prayer are spoken of warmly and seriously, without
  // jokes.
  static const String ezan =
      '🌙 Bugün hikâyede Lila ve Mina’yla ezan sesini sessizce dinledik. '
      'İsterseniz ezan vakti çocuğunuzla birlikte dinleyip sohbet edebilirsiniz.';

  static const String prayer =
      '⭐ Bugün hikâyede huzurlu bir namaz anına eşlik ettik. '
      'İsterseniz bu konuda birlikte sohbet edebilirsiniz.';
}
