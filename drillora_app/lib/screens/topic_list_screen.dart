import 'package:material_ui/material_ui.dart';

import '../data/sample_checklists.dart';
import '../data/sample_topics.dart';
import '../models/checklist_item.dart';
import '../models/drill_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';
import '../widgets/bookmark_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_badge.dart';

const List<String> _sectionOrder = <String>[
  'In Progress',
  'Not Started',
  'Completed',
];

const List<String> _statusFilters = <String>[
  'All',
  'Bookmarked',
  'In Progress',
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
  String _selectedFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DrillTopic> get _filteredTopics {
    final String query = _query.trim().toLowerCase();
    return widget.topics.where((DrillTopic topic) {
      final int topicId = widget.topics.indexOf(topic);
      if (!_matchesStatusFilter(topic, topicId)) {
        return false;
      }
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

  String _statusFor(DrillTopic topic, int topicId) =>
      getTopicStatus(topic.id, _itemsFor(topic, topicId));

  bool _matchesStatusFilter(DrillTopic topic, int topicId) {
    switch (_selectedFilter) {
      case 'Bookmarked':
        return widget.state.isBookmarked(topicId);
      case 'In Progress':
        return _statusFor(topic, topicId) == 'In Progress';
      case 'Completed':
        return _statusFor(topic, topicId) == 'Completed';
      default:
        return true;
    }
  }

  ({int total, int bookmarked, int inProgress, int completed}) _summaryStats() {
    int bookmarked = 0;
    int inProgress = 0;
    int completed = 0;
    for (int index = 0; index < widget.topics.length; index++) {
      final DrillTopic topic = widget.topics[index];
      if (widget.state.isBookmarked(index)) {
        bookmarked++;
      }
      final String status = _statusFor(topic, index);
      if (status == 'In Progress') {
        inProgress++;
      } else if (status == 'Completed') {
        completed++;
      }
    }
    return (
      total: widget.topics.length,
      bookmarked: bookmarked,
      inProgress: inProgress,
      completed: completed,
    );
  }

  Map<String, List<_TopicEntry>> _groupTopics(List<DrillTopic> topics) {
    final Map<String, List<_TopicEntry>> groups = <String, List<_TopicEntry>>{
      for (final String status in _sectionOrder) status: <_TopicEntry>[],
    };
    for (final DrillTopic topic in topics) {
      final int topicId = widget.topics.indexOf(topic);
      final String status = _statusFor(topic, topicId);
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

  Widget _buildTopicList(List<DrillTopic> filtered) {
    final Map<String, List<_TopicEntry>> groups = _groupTopics(filtered);
    final List<Widget> children = <Widget>[];
    for (final String status in _sectionOrder) {
      final List<_TopicEntry> entries = groups[status]!;
      if (entries.isEmpty) {
        continue;
      }
      children.add(_SectionHeader(status: status, count: entries.length));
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
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 16),
      children: children,
    );
  }

  Future<void> _handleRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  String _emptyMessage(int bookmarkedCount) {
    if (widget.topics.isEmpty) {
      return 'No drills here yet';
    }
    if (_selectedFilter == 'Bookmarked' && bookmarkedCount == 0) {
      return 'No bookmarked drills yet — tap the star to save one';
    }
    if (_query.trim().isNotEmpty) {
      return 'No drills match your search';
    }
    return 'No drills here yet';
  }

  IconData _emptyIcon(int bookmarkedCount) {
    if (_selectedFilter == 'Bookmarked' && bookmarkedCount == 0) {
      return Icons.bookmark_border;
    }
    if (_query.trim().isNotEmpty) {
      return Icons.search_off;
    }
    return Icons.inbox_outlined;
  }

  Widget _refreshable(Widget child) {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: AppTheme.primary,
      backgroundColor: AppTheme.surface,
      child: child,
    );
  }

  Widget _buildEmptyState(int bookmarkedCount) {
    return _refreshable(
      LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: EmptyState(
                icon: _emptyIcon(bookmarkedCount),
                message: _emptyMessage(bookmarkedCount),
              ),
            ),
          );
        },
      ),
    );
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
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SingleChildScrollView(
                key: const ValueKey<String>('status-filter-scroll'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (final String filter in _statusFilters)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          key: ValueKey<String>('status-filter-$filter'),
                          label: Text(filter),
                          selected: _selectedFilter == filter,
                          showCheckmark: false,
                          selectedColor: AppTheme.primary,
                          backgroundColor: AppTheme.surface,
                          labelStyle: const TextStyle(
                            color: AppTheme.textPrimary,
                          ),
                          onSelected: (bool selected) => setState(
                            () => _selectedFilter = filter,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SingleChildScrollView(
                key: const ValueKey<String>('category-filter-scroll'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    FilterChip(
                      key: const ValueKey<String>('category-filter-All'),
                      label: const Text('All Categories'),
                      selected: _selectedCategory == null,
                      showCheckmark: false,
                      selectedColor: AppTheme.primary,
                      backgroundColor: AppTheme.surface,
                      labelStyle: const TextStyle(
                        color: AppTheme.textPrimary,
                      ),
                      onSelected: (bool selected) => setState(
                        () => _selectedCategory = null,
                      ),
                    ),
                    for (final String category in categories) ...<Widget>[
                      const SizedBox(width: 8),
                      FilterChip(
                        key: ValueKey<String>('category-filter-$category'),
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
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: widget.state,
                builder: (BuildContext context, Widget? child) {
                  final ({
                    int total,
                    int bookmarked,
                    int inProgress,
                    int completed
                  }) stats = _summaryStats();
                  final List<DrillTopic> filtered = _filteredTopics;
                  return Column(
                    children: <Widget>[
                      _SummaryRow(
                        total: stats.total,
                        bookmarked: stats.bookmarked,
                        inProgress: stats.inProgress,
                        completed: stats.completed,
                      ),
                      Expanded(
                        child: filtered.isEmpty
                            ? _buildEmptyState(stats.bookmarked)
                            : _refreshable(_buildTopicList(filtered)),
                      ),
                    ],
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.total,
    required this.bookmarked,
    required this.inProgress,
    required this.completed,
  });

  final int total;
  final int bookmarked;
  final int inProgress;
  final int completed;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _SummaryStat(
                  label: 'Total',
                  value: total,
                  color: AppTheme.textPrimary,
                ),
              ),
              Expanded(
                child: _SummaryStat(
                  label: 'Bookmarked',
                  value: bookmarked,
                  color: AppTheme.primary,
                ),
              ),
              Expanded(
                child: _SummaryStat(
                  label: 'In Progress',
                  value: inProgress,
                  color: AppTheme.warning,
                ),
              ),
              Expanded(
                child: _SummaryStat(
                  label: 'Completed',
                  value: completed,
                  color: AppTheme.safe,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '$completed of $total drills completed',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          '$value',
          key: ValueKey<String>(
            'summary-${label.toLowerCase().replaceAll(' ', '-')}',
          ),
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
            ),
          ),
        ),
      ],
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
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
                  Expanded(
                    child: Text(
                      topic.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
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
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      formatProgress(topic.id, items),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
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
