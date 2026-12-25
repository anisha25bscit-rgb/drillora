import 'package:material_ui/material_ui.dart';

import '../data/sample_checklists.dart';
import '../data/sample_topics.dart';
import '../models/drill_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';
import 'topic_detail_screen.dart';

class TopicListScreen extends StatelessWidget {
  const TopicListScreen({
    super.key,
    required this.appState,
    this.topics = sampleTopics,
    this.onTopicTap,
  });

  final AppState appState;
  final List<DrillTopic> topics;
  final ValueChanged<DrillTopic>? onTopicTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Explore Drills',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: appState,
          builder: (context, _) {
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: topics.length,
              itemBuilder: (context, index) {
                final topic = topics[index];
                final topicKey = _topicKeyFor(topic, index);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _TopicCard(
                    topic: topic,
                    topicKey: topicKey,
                    appState: appState,
                    onTap: () {
                      final callback = onTopicTap;
                      if (callback != null) {
                        callback(topic);
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TopicDetailScreen(
                            topic: topic,
                            appState: appState,
                            topicKey: topicKey,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

int _topicKeyFor(DrillTopic topic, int index) {
  final sampleIndex = sampleTopics.indexWhere((item) => item.id == topic.id);
  return (sampleIndex >= 0 ? sampleIndex : index) + 1;
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.topic,
    required this.topicKey,
    required this.appState,
    this.onTap,
  });

  final DrillTopic topic;
  final int topicKey;
  final AppState appState;
  final VoidCallback? onTap;

  Map<String, bool> _checklistForTopic() {
    final saved =
        appState.checklistProgress[topicKey] ?? const <String, bool>{};
    return {
      for (final item in sampleChecklists)
        if (item.topicId == topic.id) item.id: saved[item.id] ?? item.isDone,
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bookmarked = appState.isBookmarked(topicKey);
    final checklist = _checklistForTopic();
    final progress = {topicKey: checklist};
    final status = getTopicStatus(topicKey, progress);
    final percentage = getCompletionPercentage(topicKey, progress);
    final statusColor = switch (status) {
      'Completed' => AppColors.safe,
      'In Progress' => AppColors.warning,
      _ => AppColors.textSecondary,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _PhaseBadge(phase: topic.phase),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      topic.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => appState.toggleBookmark(topicKey),
                    icon: Icon(
                      bookmarked
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: 26,
                    ),
                    color: bookmarked
                        ? AppColors.warning
                        : AppColors.textSecondary,
                    tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark topic',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 40,
                      height: 40,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                topic.title,
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                topic.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _ProgressBadge(status: status, color: statusColor),
                  const Spacer(),
                  Text(
                    formatProgress(topicKey, progress),
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (percentage / 100).clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: AppColors.surfaceElevated,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ),
      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        phase,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _ProgressBadge extends StatelessWidget {
  const _ProgressBadge({required this.status, required this.color});

  final String status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
