import 'package:material_ui/material_ui.dart';

import '../data/sample_checklists.dart';
import '../data/sample_topics.dart';
import '../models/checklist_item.dart';
import '../models/drill_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({
    super.key,
    required this.appState,
    this.topic,
    this.topicKey,
  });

  final AppState appState;
  final DrillTopic? topic;
  final int? topicKey;

  static const List<String> _phases = ['Before', 'During', 'After'];

  List<_ChecklistEntry> _entries() {
    final entries = <_ChecklistEntry>[];
    for (final item in sampleChecklists) {
      if (topic != null && item.topicId != topic!.id) {
        continue;
      }
      final index = sampleTopics.indexWhere((t) => t.id == item.topicId);
      if (index < 0) {
        continue;
      }
      final itemTopic = sampleTopics[index];
      final key = (topic != null && topicKey != null)
          ? topicKey!
          : index + 1;
      entries.add(
        _ChecklistEntry(
          item: item,
          topicKey: key,
          topicTitle: itemTopic.title,
          phase: itemTopic.phase,
        ),
      );
    }
    return entries;
  }

  bool _isDone(_ChecklistEntry entry) {
    final saved = appState.checklistProgress[entry.topicKey];
    return saved?[entry.item.id] ?? entry.item.isDone;
  }

  void _setEntriesDone(List<_ChecklistEntry> entries, bool isDone) {
    final updates = <({int topicKey, String itemId})>[];
    for (final entry in entries) {
      if (_isDone(entry) != isDone) {
        updates.add((topicKey: entry.topicKey, itemId: entry.item.id));
      }
    }
    if (updates.isNotEmpty) {
      appState.setChecklistItems(updates, isDone);
    }
  }

  Widget _buildItemTile(_ChecklistEntry entry, bool showTopicLabel) {
    final isDone = _isDone(entry);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _ChecklistItemTile(
        label: entry.item.label,
        topicTitle: showTopicLabel ? entry.topicTitle : null,
        isDone: isDone,
        onToggle: () => appState.setChecklistItem(
          entry.topicKey,
          entry.item.id,
          !isDone,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries();
    final showTopicLabel = topic == null;
    final textTheme = Theme.of(context).textTheme;
    final headerTitle = topic?.title ?? 'All Drills';
    final headerSubtitle = topic == null
        ? 'Before, During & After checklists'
        : '${topic!.phase} • ${topic!.category}';
    final actionButtonStyle = OutlinedButton.styleFrom(
      foregroundColor: AppColors.textPrimary,
      disabledForegroundColor: AppColors.textSecondary.withValues(alpha: 0.4),
      side: const BorderSide(color: AppColors.border),
      minimumSize: const Size(0, 46),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    );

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
            final completed = entries.where(_isDone).length;
            final total = entries.length;
            final percentage = total == 0 ? 0.0 : completed / total * 100;
            final status = total == 0 || completed == 0
                ? 'Not Started'
                : completed >= total
                ? 'Completed'
                : 'In Progress';
            final statusColor = switch (status) {
              'Completed' => AppColors.safe,
              'In Progress' => AppColors.warning,
              _ => AppColors.textSecondary,
            };
            final allDone = total > 0 && completed == total;
            final noneDone = completed == 0;

            final groups = <String, List<_ChecklistEntry>>{
              for (final phase in _phases)
                phase: [
                  for (final entry in entries)
                    if (entry.phase == phase) entry,
                ],
            };

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Text(
                  headerTitle,
                  style: textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  headerSubtitle,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: allDone
                          ? AppColors.safe.withValues(alpha: 0.45)
                          : AppColors.border,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _StatusPill(label: status, color: statusColor),
                          const Spacer(),
                          Text(
                            '$completed/$total completed',
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: 0,
                          end: (percentage / 100).clamp(0.0, 1.0),
                        ),
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: value,
                              minHeight: 8,
                              backgroundColor: AppColors.surfaceElevated,
                              color: statusColor,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: allDone
                                  ? null
                                  : () => _setEntriesDone(entries, true),
                              icon: const Icon(
                                Icons.done_all_rounded,
                                size: 18,
                              ),
                              label: const Text('Mark all'),
                              style: actionButtonStyle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: noneDone
                                  ? null
                                  : () => _setEntriesDone(entries, false),
                              icon: const Icon(
                                Icons.restart_alt_rounded,
                                size: 18,
                              ),
                              label: const Text('Reset'),
                              style: actionButtonStyle,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                for (final phase in _phases)
                  if (groups[phase]!.isNotEmpty) ...[
                    _PhaseSectionHeader(
                      phase: phase,
                      color: _phaseColor(phase),
                      completed: groups[phase]!.where(_isDone).length,
                      total: groups[phase]!.length,
                    ),
                    const SizedBox(height: 10),
                    for (final entry in groups[phase]!)
                      _buildItemTile(entry, showTopicLabel),
                    const SizedBox(height: 12),
                  ],
                if (entries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'No checklist steps available.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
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

Color _phaseColor(String phase) {
  return switch (phase) {
    'Before' => AppColors.warning,
    'During' => AppColors.primaryLight,
    'After' => AppColors.safe,
    _ => AppColors.textSecondary,
  };
}

class _ChecklistEntry {
  const _ChecklistEntry({
    required this.item,
    required this.topicKey,
    required this.topicTitle,
    required this.phase,
  });

  final ChecklistItem item;
  final int topicKey;
  final String topicTitle;
  final String phase;
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        style:
            textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ) ??
            TextStyle(color: color, fontWeight: FontWeight.w700),
        child: Text(label),
      ),
    );
  }
}

class _PhaseSectionHeader extends StatelessWidget {
  const _PhaseSectionHeader({
    required this.phase,
    required this.color,
    required this.completed,
    required this.total,
  });

  final String phase;
  final Color color;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Text(
            phase,
            style: textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Container(height: 1, color: AppColors.border)),
        const SizedBox(width: 10),
        Text(
          '$completed/$total done',
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ChecklistItemTile extends StatelessWidget {
  const _ChecklistItemTile({
    required this.label,
    required this.isDone,
    required this.onToggle,
    this.topicTitle,
  });

  final String label;
  final String? topicTitle;
  final bool isDone;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final labelStyle =
        textTheme.bodyMedium?.copyWith(
          color: isDone ? AppColors.textSecondary : AppColors.textPrimary,
          fontWeight: isDone ? FontWeight.w500 : FontWeight.w600,
          height: 1.4,
          decoration: isDone ? TextDecoration.lineThrough : null,
          decorationColor: AppColors.textSecondary,
        ) ??
        TextStyle(
          color: isDone ? AppColors.textSecondary : AppColors.textPrimary,
          fontWeight: isDone ? FontWeight.w500 : FontWeight.w600,
          height: 1.4,
          decoration: isDone ? TextDecoration.lineThrough : null,
        );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isDone
            ? AppColors.safe.withValues(alpha: 0.12)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDone
              ? AppColors.safe.withValues(alpha: 0.5)
              : AppColors.border,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: Checkbox(
                    value: isDone,
                    onChanged: (_) => onToggle(),
                    activeColor: AppColors.safe,
                    checkColor: AppColors.background,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          style: labelStyle,
                          child: Text(label),
                        ),
                        if (topicTitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            topicTitle!,
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.textSecondary.withValues(
                                alpha: 0.85,
                              ),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
