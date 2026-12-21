import 'package:material_ui/material_ui.dart';

import '../data/sample_checklists.dart';
import '../data/sample_topics.dart';
import '../models/checklist_item.dart';
import '../models/drill_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';
import '../widgets/bookmark_button.dart';
import '../widgets/progress_badge.dart';

const List<String> _sectionOrder = <String>[
  'In Progress',
  'Not Started',
  'Completed',
];

class TopicListScreen extends StatefulWidget {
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
  State<TopicListScreen> createState() => _TopicListScreenState();
}

class _TopicListScreenState extends State<TopicListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DrillTopic> get _filteredTopics {
    final String query = _query.trim().toLowerCase();
    return widget.topics.where((DrillTopic topic) {
      if (_selectedCategory != null && topic.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return <String>[
        topic.title,
        topic.summary,
        topic.category,
        topic.phase,
      ].any((String value) => value.toLowerCase().contains(query));
    }).toList();
  }

  List<ChecklistItem> _itemsFor(DrillTopic topic, int topicId) {
    final Map<String, bool> progress = widget.state.getTopicProgress(topicId);
    return widget.checklist
        .where((ChecklistItem item) => item.topicId == topic.id)
        .map(
          (ChecklistItem item) =>
              item.copyWith(isDone: progress[item.id] ?? item.isDone),
        )
        .toList();
  }

  Map<String, List<_TopicEntry>> _groupTopics(List<DrillTopic> topics) {
    final Map<String, List<_TopicEntry>> groups = <String, List<_TopicEntry>>{
      for (final String status in _sectionOrder) status: <_TopicEntry>[],
    };
    for (final DrillTopic topic in topics) {
      final int topicId = widget.topics.indexOf(topic);
      final String status = getTopicStatus(topic.id, _itemsFor(topic, topicId));
      groups
          .putIfAbsent(status, () => <_TopicEntry>[])
          .add(_TopicEntry(topic: topic, topicId: topicId));
    }
    for (final List<_TopicEntry> entries in groups.values) {
      entries.sort(
        (_TopicEntry a, _TopicEntry b) =>
            a.topic.title.toLowerCase().compareTo(b.topic.title.toLowerCase()),
      );
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final List<String> categories = widget.topics
        .map((DrillTopic topic) => topic.category)
        .toSet()
        .toList();

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Drill Topics'),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: TextField(
                controller: _searchController,
                onChanged: (String value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Search drills',
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppTheme.textSecondary,
                  ),
                  filled: true,
                  fillColor: AppTheme.surface,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: <Widget>[
                  FilterChip(
                    label: const Text('All'),
                    selected: _selectedCategory == null,
                    showCheckmark: false,
                    selectedColor: AppTheme.primary,
                    backgroundColor: AppTheme.surface,
                    labelStyle: const TextStyle(color: AppTheme.textPrimary),
                    onSelected: (bool selected) => setState(
                      () => _selectedCategory = null,
                    ),
                  ),
                  for (final String category in categories)
                    FilterChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      showCheckmark: false,
                      selectedColor: AppTheme.primary,
                      backgroundColor: AppTheme.surface,
                      labelStyle: const TextStyle(
                        color: AppTheme.textPrimary,
                      ),
                      onSelected: (bool selected) => setState(
                        () => _selectedCategory = selected ? category : null,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: widget.state,
                builder: (BuildContext context, Widget? child) {
                  final List<DrillTopic> filtered = _filteredTopics;
                  if (filtered.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No drills match your search',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    );
                  }
                  final Map<String, List<_TopicEntry>> groups =
                      _groupTopics(filtered);
                  final List<Widget> children = <Widget>[];
                  for (final String status in _sectionOrder) {
                    final List<_TopicEntry> entries = groups[status]!;
                    if (entries.isEmpty) {
                      continue;
                    }
                    children.add(
                      _SectionHeader(status: status, count: entries.length),
                    );
                    for (final _TopicEntry entry in entries) {
                      children.add(
                        _TopicCard(
                          topic: entry.topic,
                          topicId: entry.topicId,
                          checklist: widget.checklist,
                          state: widget.state,
                          onTap: widget.onTopicTap,
                        ),
                      );
                    }
                  }
                  return ListView(
                    padding: const EdgeInsets.only(bottom: 16),
                    children: children,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicEntry {
  const _TopicEntry({required this.topic, required this.topicId});

  final DrillTopic topic;
  final int topicId;
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.status, required this.count});

  final String status;
  final int count;

  @override
  Widget build(BuildContext context) {
    final Color color = ProgressBadge.colorFor(status);
    return Padding(
      key: ValueKey<String>('section-header-$status'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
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
            status,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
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
    final Map<String, bool> progress = state.getTopicProgress(topicId);
    final List<ChecklistItem> items = checklist
        .where((ChecklistItem item) => item.topicId == topic.id)
        .map(
          (ChecklistItem item) =>
              item.copyWith(isDone: progress[item.id] ?? item.isDone),
        )
        .toList();
    final String status = getTopicStatus(topic.id, items);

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
                  BookmarkButton(state: state, topicId: topicId),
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
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  ProgressBadge(status: status),
                  const Spacer(),
                  Text(
                    formatProgress(topic.id, items),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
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
