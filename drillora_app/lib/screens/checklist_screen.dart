import 'package:material_ui/material_ui.dart';

import '../data/sample_checklists.dart';
import '../data/sample_topics.dart';
import '../models/checklist_item.dart';
import '../models/drill_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';

class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({
    super.key,
    required this.topic,
    required this.appState,
    this.topicKey,
  });

  final DrillTopic topic;
  final AppState appState;
  final int? topicKey;

  int _resolveTopicKey() {
    final provided = topicKey;
    if (provided != null) {
      return provided;
    }
    final index = sampleTopics.indexWhere((item) => item.id == topic.id);
    return index + 1;
  }

  @override
  Widget build(BuildContext context) {
    final key = _resolveTopicKey();
    final items = sampleChecklists
        .where((item) => item.topicId == topic.id)
        .toList(growable: false);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Drill Checklist',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: appState,
          builder: (context, _) {
            final saved =
                appState.checklistProgress[key] ?? const <String, bool>{};
            final merged = <String, bool>{
              for (final item in items) item.id: saved[item.id] ?? item.isDone,
            };
            final progress = {key: merged};
            final status = getTopicStatus(key, progress);
            final percentage = getCompletionPercentage(key, progress);
            final statusColor = switch (status) {
              'Completed' => AppColors.safe,
              'In Progress' => AppColors.warning,
              _ => AppColors.textSecondary,
            };

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Text(
                  topic.title,
                  style: textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${topic.phase} • ${topic.category}',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              status,
                              style: textTheme.labelSmall?.copyWith(
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            formatProgress(key, progress),
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: (percentage / 100).clamp(0.0, 1.0),
                          minHeight: 8,
                          backgroundColor: AppColors.surfaceElevated,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Check off each step to track your readiness.',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'No checklist steps available for this drill.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                else
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ChecklistTile(
                        item: item,
                        isDone: merged[item.id] ?? item.isDone,
                        onChanged: () =>
                            appState.toggleChecklistItem(key, item.id),
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ChecklistTile extends StatelessWidget {
  const _ChecklistTile({
    required this.item,
    required this.isDone,
    required this.onChanged,
  });

  final ChecklistItem item;
  final bool isDone;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: CheckboxListTile(
        value: isDone,
        onChanged: (_) => onChanged(),
        activeColor: AppColors.safe,
        checkColor: AppColors.background,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        title: Text(
          item.label,
          style: textTheme.bodyMedium?.copyWith(
            color: isDone ? AppColors.textSecondary : AppColors.textPrimary,
            fontWeight: isDone ? FontWeight.w500 : FontWeight.w600,
            height: 1.4,
            decoration: isDone ? TextDecoration.lineThrough : null,
            decorationColor: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
