import 'package:eddep/features/story_world/data/shared_preferences_story_memory_repository.dart';
import 'package:eddep/features/story_world/domain/story.dart';
import 'package:eddep/features/story_world/domain/story_scripts.dart';
import 'package:eddep/features/story_world/domain/story_step.dart';
import 'package:eddep/features/story_world/domain/story_world.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every sentence a story can say, following all branches.
Set<String> _sentences(StoryId id) {
  final Set<String> lines = <String>{};
  void walk(List<StoryStep> steps, StoryChoices choices) {
    for (final StoryStep step in steps) {
      switch (step) {
        case Say():
          lines.add(step.text);
        case Ask():
          for (final List<StoryStep> reaction in step.reactions.values) {
            walk(reaction, choices);
          }
          lines.addAll(step.hints.values);
        case Branch():
          walk(step.build(<String, String>{'first': 'efe'}), choices);
          walk(step.build(<String, String>{'first': 'mina'}), choices);
        case Song():
          lines.addAll(step.lines);
        case Pause() || SetScene() || Mark() || Recording() || PlayClip():
          break;
      }
    }
  }

  for (final StoryChapter chapter in StoryScripts.of(id).chapters) {
    walk(chapter.steps, <String, String>{});
  }
  return lines;
}

void main() {
  group('worlds and doors', () {
    test('all four worlds exist and each page has three doors', () {
      expect(StoryWorld.values, hasLength(4));
      for (final StoryWorld world in StoryWorld.values) {
        expect(StoryScripts.portalsOf(world), hasLength(3), reason: world.name);
      }
    });

    test(
      'the prayer garden offers the call to prayer, ablution and prayer',
      () {
        expect(
          StoryScripts.portalsOf(
            StoryWorld.prayerGarden,
          ).map((StoryPortal p) => p.story),
          <StoryId>[StoryId.ezan, StoryId.ablution, StoryId.prayer],
        );
      },
    );

    test('every door points to a chapter that exists', () {
      for (final StoryWorld world in StoryWorld.values) {
        for (final StoryPortal portal in StoryScripts.portalsOf(world)) {
          final Story story = StoryScripts.of(portal.story);
          expect(story.world, world);
          expect(portal.chapter, lessThan(story.chapters.length));
        }
      }
    });
  });

  group('specified sentences and songs', () {
    test('seed story closing sentences and song', () {
      final Set<String> lines = _sentences(StoryId.seedAndFlower);
      expect(
        lines,
        contains('Bir tohum büyüdü, kelebek de güzel bir çiçek buldu.'),
      );
      expect(
        lines,
        contains(
          'Allah doğayı ne güzel yaratmış; çiçekler, kelebekler ve kuşlar bu güzel düzende birlikte yaşıyor.',
        ),
      );
      expect(
        lines,
        containsAll(<String>[
          'Minik tohum uyandı,',
          'Kelebek çiçeğe kondu.',
          'Ne güzel bir düzen kurmuş!',
        ]),
      );
    });

    test('kite story closing sentence and song', () {
      final Set<String> lines = _sentences(StoryId.kite);
      expect(
        lines,
        contains(
          'Herkes oyuna katılabildi. Allah’ın sevdiği güzel davranışlardan biri de birbirimize yardım etmek. Teşekkürler!',
        ),
      );
      expect(
        lines,
        containsAll(<String>['El ele, el ele,', 'Ne güzel oyun böyle!']),
      );
    });

    test('call to prayer dialogue', () {
      final Set<String> lines = _sentences(StoryId.ezan);
      expect(
        lines,
        containsAll(<String>[
          'Bak, ne güzel bir ses yükseliyor. Ezan okunuyor; haydi birlikte dinleyelim.',
          'Lila, ezan namaz vaktinin geldiğini haber veriyor, değil mi?',
          'Evet, namaz vaktinin geldiğini haber veriyor.',
        ]),
      );
    });

    test(
      'Lila does not speak during the call to prayer, nor a song follows',
      () {
        final List<StoryStep> steps = StoryScripts.ezan.chapters.first.steps;
        final int at = steps.indexWhere((StoryStep s) => s is Recording);
        expect(at, greaterThan(0));
        // Nothing between the recording's start and end asks or speaks: the
        // step right after it is the scene change back to the garden.
        expect(steps[at + 1], isA<SetScene>());
        expect(steps.whereType<Song>(), isEmpty);
      },
    );

    test(
      'ablution follows the required order and keeps washing and wiping apart',
      () {
        final Ask ask = StoryScripts.ablution.chapters.first.steps
            .whereType<Ask>()
            .single;
        expect(ask.ordered, isTrue);
        expect(ask.options.map((StoryOption o) => o.id), <String>[
          'hands',
          'mouthNose',
          'face',
          'arms',
          'head',
          'feet',
        ]);
        final Set<String> lines = _sentences(StoryId.ablution);
        expect(lines, contains('Başımıza ıslak elle mesh ediyoruz.'));
        expect(lines, contains('Kollarımızı dirseklere kadar yıkıyoruz.'));
        expect(lines, contains('Ayaklarımızı bileklerle birlikte yıkıyoruz.'));
        expect(
          lines,
          containsAll(<String>[
            'Önce eller: şıp şıp şıp!',
            'Namaza hazırlanırız!',
          ]),
        );
      },
    );

    test(
      'prayer story gives the child the choice to watch or look at the stars',
      () {
        final Ask ask = StoryScripts.prayer.chapters.first.steps
            .whereType<Ask>()
            .single;
        expect(ask.mode, AskMode.choose);
        expect(ask.options.map((StoryOption o) => o.id), <String>[
          'watch',
          'stars',
        ]);
        expect(
          _sentences(StoryId.prayer),
          contains(
            'Şimdi namaz kılacağım. İstersen beni izleyebilir ya da bahçedeki yıldızları sessizce seyredebilirsin.',
          ),
        );
      },
    );
  });

  group('memories', () {
    test('are kept across launches', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final SharedPreferencesStoryMemoryRepository first =
          SharedPreferencesStoryMemoryRepository(prefs);
      expect(first.load(), isEmpty);

      await first.save(<StoryId>{StoryId.kite, StoryId.ezan});

      final SharedPreferencesStoryMemoryRepository second =
          SharedPreferencesStoryMemoryRepository(
            await SharedPreferences.getInstance(),
          );
      expect(second.load(), <StoryId>{StoryId.kite, StoryId.ezan});
    });

    test('ignore names that no longer exist', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'story_memories_v1': <String>['picnic', 'gone'],
      });
      final SharedPreferencesStoryMemoryRepository repository =
          SharedPreferencesStoryMemoryRepository(
            await SharedPreferences.getInstance(),
          );
      expect(repository.load(), <StoryId>{StoryId.picnic});
    });
  });
}
