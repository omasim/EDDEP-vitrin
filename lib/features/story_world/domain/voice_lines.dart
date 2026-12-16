import '../../awakening_sky/domain/awakening_script.dart';
import 'story.dart';
import 'story_scripts.dart';
import 'story_step.dart';
import 'story_world.dart';

/// Where a sentence is said.
enum VoiceKind { line, hint, songVerse }

/// One sentence of the app that is spoken aloud.
class VoiceLine {
  const VoiceLine(this.speaker, this.text, this.where, this.kind);

  final Speaker speaker;
  final String text;

  /// Human-readable place ("Tohum ve çiçek: soru"), for the voice-over list.
  final String where;
  final VoiceKind kind;
}

/// Sentences outside the stories.
abstract final class MapScript {
  static const List<String> introduction = <String>[
    'Vay! Çiçeğimiz bizi yeni dünyalara getirdi.',
    'Doğayı keşfedebilir, arkadaşlarımıza iyilik yapabilir, soframıza teşekkür edebilir ya da huzurlu bahçemizi ziyaret edebiliriz.',
    'Hangisine birlikte gidelim?',
  ];
  static const String reminder = 'Hangisine birlikte gidelim?';

  /// Said on a world's page.
  static const String worldQuestion = 'Hangisiyle başlayalım?';

  /// First hint for older children: a question instead of a pointer.
  static const String questionHint = 'Sence şimdi hangisine dokunalım?';

  /// Lila's call to the child while the butterfly leaves (opening journey).
  static const String catchTheButterfly =
      'Hadi çocuklar, kelebeği yakalayalım!';
}

/// Every sentence the app speaks, for the voice-over list. Sentences that are
/// said in several places appear once.
List<VoiceLine> allVoiceLines() {
  final List<VoiceLine> lines = <VoiceLine>[];
  final Set<String> seen = <String>{};

  void add(Speaker speaker, String text, String where, VoiceKind kind) {
    if (seen.add(text)) lines.add(VoiceLine(speaker, text, where, kind));
  }

  void walk(List<StoryStep> steps, String where) {
    for (final StoryStep step in steps) {
      switch (step) {
        case Say():
          add(step.speaker, step.text, where, VoiceKind.line);
        case PlayClip():
          final Say? say = step.say;
          if (say != null) add(say.speaker, say.text, where, VoiceKind.line);
        case Ask():
          for (final String hint in step.hints.values) {
            add(step.hintSpeaker, hint, '$where: ipucu', VoiceKind.hint);
          }
          for (final List<StoryStep> reaction in step.reactions.values) {
            walk(reaction, where);
          }
        case Branch():
          walk(step.build(<String, String>{'first': 'efe'}), where);
          walk(step.build(<String, String>{'first': 'mina'}), where);
        case Song():
          for (final String verse in step.lines) {
            add(Speaker.lila, verse, '$where: şarkı', VoiceKind.songVerse);
          }
        case Pause() || SetScene() || Mark() || Recording():
          break;
      }
    }
  }

  add(
    Speaker.lila,
    AwakeningScript.greeting.first.text,
    'Açılış',
    VoiceKind.line,
  );
  for (final NarrationLine line in AwakeningScript.greeting.skip(1)) {
    add(Speaker.lila, line.text, 'Açılış', VoiceKind.line);
  }
  add(
    Speaker.lila,
    AwakeningScript.flowerPrompt.text,
    'Açılış',
    VoiceKind.line,
  );
  add(
    Speaker.lila,
    MapScript.catchTheButterfly,
    'Açılış yolculuğu',
    VoiceKind.line,
  );
  for (final String line in MapScript.introduction) {
    add(Speaker.lila, line, 'Harita', VoiceKind.line);
  }
  add(Speaker.lila, MapScript.worldQuestion, 'Dünya sayfası', VoiceKind.line);
  add(Speaker.lila, MapScript.questionHint, 'İpucu (5–6 yaş)', VoiceKind.hint);

  for (final StoryId id in StoryId.values) {
    final Story story = StoryScripts.of(id);
    for (final StoryChapter chapter in story.chapters) {
      walk(chapter.steps, id.title);
    }
  }
  return lines;
}
