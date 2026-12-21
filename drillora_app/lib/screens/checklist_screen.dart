import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../data/sample_checklists.dart';
import '../models/checklist_item.dart';
import '../models/drill_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';
import '../widgets/empty_state.dart';

const List<String> _phaseOrder = <String>['Before', 'During', 'After'];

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

class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({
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
        final List<ChecklistItem> items = checklist
            .where((ChecklistItem item) => item.topicId == topic.id)
            .map(
              (ChecklistItem item) =>
                  item.copyWith(isDone: progress[item.id] ?? item.isDone),
            )
            .toList();
        final int completed =
            items.where((ChecklistItem item) => item.isDone).length;
        final int total = items.length;
        final double ratio = total == 0 ? 0 : completed / total;

        return Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            title: Text(
              topic.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: SafeArea(
            child: Column(
              children: <Widget>[
                _ProgressHeader(
                  label: formatProgress(topic.id, items),
                  ratio: ratio,
                ),
                _ActionBar(
                  enabled: items.isNotEmpty,
                  onMarkAll: () => state.setAllChecklistItems(
                    topicId,
                    items.map((ChecklistItem item) => item.id),
                    isDone: true,
                  ),
                  onReset: () => state.setAllChecklistItems(
                    topicId,
                    items.map((ChecklistItem item) => item.id),
                    isDone: false,
                  ),
                ),
                Expanded(child: _buildPhaseList(items)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhaseList(List<ChecklistItem> items) {
    if (items.isEmpty) {
      return const EmptyState(
        icon: Icons.checklist,
        message: 'No checklist items for this drill.',
      );
    }

    final Map<String, List<ChecklistItem>> grouped =
        <String, List<ChecklistItem>>{
      for (final String phase in _phaseOrder) phase: <ChecklistItem>[],
    };
    for (final ChecklistItem item in items) {
      final String phase = item.phase.isEmpty ? topic.phase : item.phase;
      grouped.putIfAbsent(phase, () => <ChecklistItem>[]).add(item);
    }

    final List<String> phases = <String>[
      ..._phaseOrder.where((String phase) => grouped[phase]!.isNotEmpty),
      ...grouped.keys.where(
        (String phase) =>
            !_phaseOrder.contains(phase) && grouped[phase]!.isNotEmpty,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: <Widget>[
        for (final String phase in phases) ...<Widget>[
          _PhaseHeader(phase: phase, count: grouped[phase]!.length),
          for (final ChecklistItem item in grouped[phase]!)
            _ChecklistTile(
              key: ValueKey<String>(item.id),
              item: item,
              onChanged: () => state.toggleChecklistItem(topicId, item.id),
            ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.label, required this.ratio});

  final String label;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.checklist, color: AppTheme.primary),
              const SizedBox(width: 12),
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(4)),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: ratio),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              builder: (
                BuildContext context,
                double value,
                Widget? child,
              ) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: AppTheme.surfaceAlt,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppTheme.primary,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.enabled,
    required this.onMarkAll,
    required this.onReset,
  });

  final bool enabled;
  final VoidCallback onMarkAll;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextButton.icon(
              onPressed: enabled ? onMarkAll : null,
              icon: const Icon(Icons.done_all, size: 20),
              label: const Text('Mark all'),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primary,
              ),
            ),
          ),
          Expanded(
            child: TextButton.icon(
              onPressed: enabled ? onReset : null,
              icon: const Icon(Icons.refresh, size: 20),
              label: const Text('Reset'),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhaseHeader extends StatelessWidget {
  const _PhaseHeader({required this.phase, required this.count});

  final String phase;
  final int count;

  @override
  Widget build(BuildContext context) {
    final Color color = _phaseColor(phase);
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Row(
        children: <Widget>[
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.all(Radius.circular(2)),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            phase.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$count ${count == 1 ? 'item' : 'items'}',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistTile extends StatefulWidget {
  const _ChecklistTile({
    super.key,
    required this.item,
    required this.onChanged,
  });

  final ChecklistItem item;
  final VoidCallback onChanged;

  @override
  State<_ChecklistTile> createState() => _ChecklistTileState();
}

class _ChecklistTileState extends State<_ChecklistTile> {
  static const Duration _tapCooldown = Duration(milliseconds: 200);

  Duration? _lastToggleAt;

  void _handleTap() {
    final Duration now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    final Duration? lastToggleAt = _lastToggleAt;
    if (lastToggleAt != null && now - lastToggleAt < _tapCooldown) {
      return;
    }
    _lastToggleAt = now;
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final ChecklistItem item = widget.item;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: item.isDone ? AppTheme.surfaceAlt : AppTheme.surface,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(
          color: item.isDone
              ? AppTheme.safe.withValues(alpha: 0.6)
              : AppTheme.surfaceAlt,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _handleTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: IgnorePointer(
                      child: AnimatedScale(
                        scale: item.isDone ? 1 : 0.92,
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutBack,
                        child: Checkbox(
                          value: item.isDone,
                          onChanged: (_) {},
                          activeColor: AppTheme.primary,
                          side: const BorderSide(
                            color: AppTheme.textSecondary,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    style: TextStyle(
                      color: item.isDone
                          ? AppTheme.textSecondary
                          : AppTheme.textPrimary,
                      fontSize: 15,
                      fontWeight:
                          item.isDone ? FontWeight.w400 : FontWeight.w500,
                      decoration: item.isDone
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      decorationColor: AppTheme.textSecondary,
                    ),
                    child: Text(item.label),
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
