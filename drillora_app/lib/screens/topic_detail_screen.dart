import 'package:material_ui/material_ui.dart';

import '../data/sample_checklists.dart';
import '../data/sample_topics.dart';
import '../models/drill_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'checklist_screen.dart';
import 'reference_screen.dart';

class TopicDetailScreen extends StatelessWidget {
  const TopicDetailScreen({
    super.key,
    required this.topic,
    required this.appState,
    this.topicKey,
    this.onOpenChecklist,
    this.onOpenReference,
  });

  final DrillTopic topic;
  final AppState appState;
  final int? topicKey;
  final VoidCallback? onOpenChecklist;
  final VoidCallback? onOpenReference;

  int _resolveTopicKey() {
    final provided = topicKey;
    if (provided != null) {
      return provided;
    }
    final index = sampleTopics.indexWhere((item) => item.id == topic.id);
    return index + 1;
  }

  bool _hasChecklist() {
    return sampleChecklists.any((item) => item.topicId == topic.id);
  }

  void _handleOpenReference(BuildContext context) {
    final callback = onOpenReference;
    if (callback != null) {
      callback();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReferenceScreen(topic: topic),
      ),
    );
  }

  void _handleOpenChecklist(BuildContext context) {
    final callback = onOpenChecklist;
    if (callback != null) {
      callback();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChecklistScreen(
          topic: topic,
          appState: appState,
          topicKey: _resolveTopicKey(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final key = _resolveTopicKey();
    final hasChecklist = _hasChecklist();
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final bookmarked = appState.isBookmarked(key);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              topic.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            actions: [
              IconButton(
                onPressed: () => appState.toggleBookmark(key),
                icon: Icon(
                  bookmarked ? Icons.star_rounded : Icons.star_border_rounded,
                  size: 28,
                ),
                color: bookmarked
                    ? AppColors.warning
                    : AppColors.textSecondary,
                tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark topic',
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _PhaseBadge(phase: topic.phase),
                    _CategoryChip(category: topic.category),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    topic.summary,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                const _SectionTitle(
                  title: 'Explanation',
                  icon: Icons.menu_book_rounded,
                ),
                const SizedBox(height: 10),
                Text(
                  topic.explanation,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 26),
                const _SectionTitle(
                  title: 'Examples',
                  icon: Icons.format_list_numbered_rounded,
                ),
                const SizedBox(height: 12),
                _ExamplesList(examples: topic.examples),
                const SizedBox(height: 26),
                const _SectionTitle(
                  title: 'Key Points',
                  icon: Icons.lightbulb_rounded,
                ),
                const SizedBox(height: 12),
                _KeyPointsCard(keyPoints: topic.keyPoints),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _handleOpenReference(context),
                    icon: const Icon(Icons.speed_rounded),
                    label: const Text('Quick Reference'),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: hasChecklist
                        ? () => _handleOpenChecklist(context)
                        : null,
                    icon: Icon(
                      hasChecklist
                          ? Icons.checklist_rounded
                          : Icons.hourglass_empty_rounded,
                    ),
                    label: Text(
                      hasChecklist
                          ? 'Open Drill Checklist'
                          : 'Checklist coming soon',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PhaseBadge extends StatelessWidget {
  const _PhaseBadge({required this.phase});

  final String phase;

  Color get _color {
    return switch (phase) {
      'Before' => AppColors.warning,
      'During' => AppColors.primaryLight,
      'After' => AppColors.safe,
      _ => AppColors.textSecondary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        phase,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.category_rounded,
            size: 14,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 6),
          Text(
            category,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryLight),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ExamplesList extends StatelessWidget {
  const _ExamplesList({required this.examples});

  final List<String> examples;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: AppColors.textSecondary,
      height: 1.5,
    );

    return Column(
      children: [
        for (var index = 0; index < examples.length; index++)
          Padding(
            padding: EdgeInsets.only(
              bottom: index == examples.length - 1 ? 0 : 12,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.primaryLight,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(examples[index], style: textStyle),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _KeyPointsCard extends StatelessWidget {
  const _KeyPointsCard({required this.keyPoints});

  final List<String> keyPoints;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var index = 0; index < keyPoints.length; index++)
            Padding(
              padding: EdgeInsets.only(
                bottom: index == keyPoints.length - 1 ? 0 : 12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.lightbulb_rounded,
                      size: 18,
                      color: AppColors.warning,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      keyPoints[index],
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        height: 1.45,
                      ),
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
