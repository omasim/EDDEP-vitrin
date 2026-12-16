import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../story_world/domain/story_completion.dart';
import '../../../story_world/domain/story_world.dart';
import '../../../story_world/presentation/painting/world_art.dart';
import '../../../story_world/presentation/providers/story_providers.dart';
import '../../../story_world/presentation/state/story_player_state.dart';
import '../../../story_world/presentation/widgets/memory_badge.dart';
import 'parent_format.dart';
import 'parent_guard.dart';

/// The illustrated history of finished stories, newest first. A story can be
/// played again from here.
class ParentHistoryScreen extends ConsumerWidget {
  const ParentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<StoryCompletion> history = ref.watch(storyHistoryProvider);
    final List<_Entry> entries = _entriesOf(history);

    return ParentGuard(
      child: Scaffold(
        appBar: AppBar(title: const Text('Tamamlanan hikâyeler')),
        body: SafeArea(
          child: entries.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Henüz tamamlanan hikâye yok. Bir hikâye bittiğinde burada resmiyle görünür.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: entries.length,
                      separatorBuilder: (BuildContext context, int i) =>
                          const SizedBox(height: 12),
                      itemBuilder: (BuildContext context, int i) =>
                          _StoryCard(entry: entries[i]),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  static List<_Entry> _entriesOf(List<StoryCompletion> history) {
    final Map<StoryId, _Entry> byStory = <StoryId, _Entry>{};
    for (final StoryCompletion c in history) {
      final _Entry? old = byStory[c.story];
      byStory[c.story] = _Entry(
        story: c.story,
        times: (old?.times ?? 0) + 1,
        last: old == null || c.completedAt.isAfter(old.last)
            ? c.completedAt
            : old.last,
      );
    }
    return byStory.values.toList()
      ..sort((_Entry a, _Entry b) => b.last.compareTo(a.last));
  }
}

class _Entry {
  const _Entry({required this.story, required this.times, required this.last});

  final StoryId story;
  final int times;
  final DateTime last;
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.entry});

  final _Entry entry;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            height: 140,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                ExcludeSemantics(
                  child: Image.asset(
                    WorldArt.assetOf(entry.story.world),
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, 0.35),
                  ),
                ),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: ExcludeSemantics(
                    child: MemoryBadge(story: entry.story, size: 64),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        entry.story.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${entry.story.world.title} · ${entry.times} kez tamamlandı\nSon: ${formatDateTime(entry.last)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.replay),
                  label: const Text('Yeniden oynat'),
                  // Leaves the parent area: the story opens in the children's
                  // world with the map behind it.
                  onPressed: () => context.go(
                    AppRoutes.storyLocation(StoryRun(entry.story)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
