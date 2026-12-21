import 'package:material_ui/material_ui.dart';

import '../data/sample_checklists.dart';
import '../data/sample_topics.dart';
import '../models/checklist_item.dart';
import '../models/drill_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';

class TopicListScreen extends StatelessWidget {
  const TopicListScreen({
    super.key,
    required this.state,
    this.topics = sampleTopics,
    this.checklist = sampleChecklists,
    this.onTopicTap,
  });

  final AppState state;
  final List<DrillTopic> topics;
  final List<ChecklistItem> checklist;
  final void Function(DrillTopic topic)? onTopicTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Drill Topics'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: state,
          builder: (BuildContext context, Widget? child) {
            return ListView.builder(
              itemCount: topics.length,
              itemBuilder: (BuildContext context, int index) {
                return _TopicCard(
                  topic: topics[index],
                  topicId: index,
                  checklist: checklist,
                  state: state,
                  onTap: onTopicTap,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.topic,
    required this.topicId,
    required this.checklist,
    required this.state,
    required this.onTap,
  });

  final DrillTopic topic;
  final int topicId;
  final List<ChecklistItem> checklist;
  final AppState state;
  final void Function(DrillTopic topic)? onTap;

  @override
  Widget build(BuildContext context) {
    final bool bookmarked = state.isBookmarked(topicId);
    final Map<String, bool> progress = state.getTopicProgress(topicId);
    final List<ChecklistItem> items = checklist
        .where((ChecklistItem item) => item.topicId == topic.id)
        .map(
          (ChecklistItem item) =>
              item.copyWith(isDone: progress[item.id] ?? item.isDone),
        )
        .toList();

    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap == null ? null : () => onTap!(topic),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      topic.title,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark',
                    onPressed: () => state.toggleBookmark(topicId),
                    icon: Icon(
                      bookmarked ? Icons.star : Icons.star_border,
                      color: bookmarked
                          ? AppTheme.warning
                          : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  _Badge(label: topic.phase, color: _phaseColor(topic.phase)),
                  const SizedBox(width: 8),
                  Text(
                    topic.category,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  _Badge(
                    label: formatProgress(topic.id, items),
                    color: AppTheme.primary,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                topic.summary,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _phaseColor(String phase) {
    switch (phase) {
      case 'Before':
        return AppTheme.warning;
      case 'During':
        return AppTheme.primary;
      case 'After':
        return AppTheme.safe;
      default:
        return AppTheme.textSecondary;
    }
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        border: Border.all(color: color),
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
