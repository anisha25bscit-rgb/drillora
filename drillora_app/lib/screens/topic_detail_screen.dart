import 'package:material_ui/material_ui.dart';

import '../data/sample_checklists.dart';
import '../models/checklist_item.dart';
import '../models/drill_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';
import '../widgets/bookmark_button.dart';
import '../widgets/progress_badge.dart';
import 'checklist_screen.dart';
import 'reference_screen.dart';

class TopicDetailScreen extends StatelessWidget {
  const TopicDetailScreen({
    super.key,
    required this.topic,
    required this.topicId,
    required this.state,
    this.checklist = sampleChecklists,
  });

  final DrillTopic topic;
  final int topicId;
  final AppState state;
  final List<ChecklistItem> checklist;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, Widget? child) {
        final Map<String, bool> progress = state.getTopicProgress(topicId);
        final List<ChecklistItem> topicChecklist = checklist
            .where((ChecklistItem item) => item.topicId == topic.id)
            .map(
              (ChecklistItem item) =>
                  item.copyWith(isDone: progress[item.id] ?? item.isDone),
            )
            .toList();
        final bool hasChecklist = topicChecklist.isNotEmpty;
        final String status = getTopicStatus(topic.id, topicChecklist);
        return Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            title: Text(
              topic.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: <Widget>[
              BookmarkButton(
                state: state,
                topicId: topicId,
                unbookmarkedColor: AppTheme.textPrimary,
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      topic.title,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        _Badge(
                          label: topic.phase,
                          color: _phaseColor(topic.phase),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            topic.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        ProgressBadge(status: status),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            formatProgress(topic.id, topicChecklist),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      topic.summary,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 17,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      topic.explanation,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _Section(title: 'Examples', items: topic.examples),
                    const SizedBox(height: 24),
                    _Section(title: 'Key Points', items: topic.keyPoints),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed:
                            hasChecklist ? () => _openChecklist(context) : null,
                        icon: Icon(
                          Icons.checklist,
                          color: hasChecklist
                              ? AppTheme.textPrimary
                              : AppTheme.textSecondary,
                        ),
                        label: Text(
                          hasChecklist
                              ? 'Open Drill Checklist'
                              : 'Checklist coming soon',
                          style: TextStyle(
                            color: hasChecklist
                                ? AppTheme.textPrimary
                                : AppTheme.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: AppTheme.textPrimary,
                          disabledBackgroundColor: AppTheme.surfaceAlt,
                          disabledForegroundColor: AppTheme.textSecondary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _openReference(context),
                        icon: const Icon(Icons.bolt, size: 20),
                        label: const Text('Quick Reference'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primary,
                          side: const BorderSide(color: AppTheme.primary),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _openChecklist(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ChecklistScreen(
          topic: topic,
          topicId: topicId,
          state: state,
          checklist: checklist,
        ),
      ),
    );
  }

  void _openReference(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ReferenceScreen(topic: topic),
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

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.primary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...items.map<Widget>(
          (String item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  '• ',
                  style: TextStyle(color: AppTheme.warning, fontSize: 16),
                ),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
