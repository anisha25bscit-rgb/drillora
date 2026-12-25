import 'package:material_ui/material_ui.dart';

import '../data/sample_checklists.dart';
import '../data/sample_topics.dart';
import '../models/drill_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';
import '../utils/storage.dart';
import '../widgets/bookmark_button.dart';
import '../widgets/status_badge.dart';
import 'topic_detail_screen.dart';

enum _TopicFilter { all, bookmarked, inProgress, completed }

class TopicListScreen extends StatefulWidget {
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
  State<TopicListScreen> createState() => _TopicListScreenState();
}

class _TopicListScreenState extends State<TopicListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;
  _TopicFilter _selectedFilter = _TopicFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _categories {
    final categories = {
      for (final topic in widget.topics) topic.category,
    }.toList()..sort();
    return categories;
  }

  List<DrillTopic> get _filteredTopics {
    final query = _searchController.text.trim().toLowerCase();
    return widget.topics.where((topic) {
      final matchesCategory =
          _selectedCategory == null || topic.category == _selectedCategory;
      if (!matchesCategory) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return topic.title.toLowerCase().contains(query) ||
          topic.summary.toLowerCase().contains(query) ||
          topic.category.toLowerCase().contains(query) ||
          topic.phase.toLowerCase().contains(query);
    }).toList();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
  }

  Future<void> _handleRefresh() async {
    try {
      await AppStorage.loadInto(widget.appState);
    } catch (_) {}
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  Widget _emptyStateFor({
    required bool hasQueryOrCategory,
    required int bookmarkedCount,
  }) {
    if (_selectedFilter == _TopicFilter.bookmarked && bookmarkedCount == 0) {
      return const _EmptyState(
        icon: Icons.star_border_rounded,
        title: 'No bookmarked drills yet — tap the star to save one',
        subtitle: 'Tap the star on any drill to keep it handy here.',
      );
    }
    if (hasQueryOrCategory) {
      return const _EmptyState(
        icon: Icons.search_off_rounded,
        title: 'No drills match your search',
        subtitle: 'Try a different keyword or category.',
      );
    }
    return const _EmptyState(
      icon: Icons.inbox_rounded,
      title: 'No drills here yet',
      subtitle: 'Try another filter or check back soon for new drills.',
    );
  }

  int _topicKeyFor(DrillTopic topic) {
    final sampleIndex = sampleTopics.indexWhere((item) => item.id == topic.id);
    if (sampleIndex >= 0) {
      return sampleIndex + 1;
    }
    final index = widget.topics.indexOf(topic);
    return (index >= 0 ? index : 0) + 1;
  }

  String _statusFor(DrillTopic topic) {
    final key = _topicKeyFor(topic);
    final progress = {
      key: _checklistForTopic(topic, key, widget.appState),
    };
    return getTopicStatus(key, progress);
  }

  String _filterLabel(_TopicFilter filter) {
    return switch (filter) {
      _TopicFilter.all => 'All',
      _TopicFilter.bookmarked => 'Bookmarked',
      _TopicFilter.inProgress => 'In Progress',
      _TopicFilter.completed => 'Completed',
    };
  }

  List<_TopicSection> _groupTopics(List<DrillTopic> topics) {
    final grouped = <String, List<DrillTopic>>{
      'In Progress': <DrillTopic>[],
      'Not Started': <DrillTopic>[],
      'Completed': <DrillTopic>[],
    };
    for (final topic in topics) {
      grouped[_statusFor(topic)]!.add(topic);
    }

    final sections = <_TopicSection>[];
    for (final status in const ['In Progress', 'Not Started', 'Completed']) {
      final items = grouped[status]!;
      if (items.isEmpty) {
        continue;
      }
      items.sort((a, b) {
        final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
        return byTitle != 0 ? byTitle : a.id.compareTo(b.id);
      });
      sections.add(_TopicSection(status: status, topics: items));
    }
    return sections;
  }

  @override
  Widget build(BuildContext context) {
    final categories = _categories;
    final filteredTopics = _filteredTopics;
    final hasQuery = _searchController.text.isNotEmpty;
    final hasQueryOrCategory =
        _searchController.text.trim().isNotEmpty || _selectedCategory != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Explore Drills',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                autocorrect: false,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search drills, phases, categories...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textSecondary,
                  ),
                  suffixIcon: hasQuery
                      ? IconButton(
                          onPressed: _clearSearch,
                          icon: const Icon(Icons.close_rounded),
                          color: AppColors.textSecondary,
                          tooltip: 'Clear search',
                        )
                      : null,
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _CategoryChip(
                    key: const ValueKey('category-filter-All'),
                    label: 'All',
                    selected: _selectedCategory == null,
                    onSelected: () => setState(() => _selectedCategory = null),
                  ),
                  for (final category in categories) ...[
                    const SizedBox(width: 8),
                    _CategoryChip(
                      key: ValueKey('category-filter-$category'),
                      label: category,
                      selected: _selectedCategory == category,
                      onSelected: () =>
                          setState(() => _selectedCategory = category),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListenableBuilder(
                listenable: widget.appState,
                builder: (context, _) {
                  final statuses = <DrillTopic, String>{
                    for (final topic in widget.topics) topic: _statusFor(topic),
                  };
                  var bookmarkedCount = 0;
                  var inProgressCount = 0;
                  var completedCount = 0;
                  for (final topic in widget.topics) {
                    if (widget.appState.isBookmarked(_topicKeyFor(topic))) {
                      bookmarkedCount++;
                    }
                    final status = statuses[topic];
                    if (status == 'In Progress') {
                      inProgressCount++;
                    } else if (status == 'Completed') {
                      completedCount++;
                    }
                  }

                  final visibleTopics = filteredTopics.where((topic) {
                    return switch (_selectedFilter) {
                      _TopicFilter.all => true,
                      _TopicFilter.bookmarked =>
                        widget.appState.isBookmarked(_topicKeyFor(topic)),
                      _TopicFilter.inProgress =>
                        statuses[topic] == 'In Progress',
                      _TopicFilter.completed => statuses[topic] == 'Completed',
                    };
                  }).toList();
                  final sections = _groupTopics(visibleTopics);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _SummaryRow(
                          total: widget.topics.length,
                          bookmarked: bookmarkedCount,
                          inProgress: inProgressCount,
                          completed: completedCount,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            for (var index = 0;
                                index < _TopicFilter.values.length;
                                index++) ...[
                              if (index > 0) const SizedBox(width: 8),
                              _CategoryChip(
                                key: ValueKey(
                                  'status-filter-${_filterLabel(_TopicFilter.values[index])}',
                                ),
                                label: _filterLabel(
                                  _TopicFilter.values[index],
                                ),
                                selected:
                                    _selectedFilter ==
                                    _TopicFilter.values[index],
                                onSelected: () => setState(() {
                                  _selectedFilter =
                                      _TopicFilter.values[index];
                                }),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _handleRefresh,
                          color: AppColors.primaryLight,
                          backgroundColor: AppColors.surface,
                          child: visibleTopics.isEmpty
                              ? CustomScrollView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  slivers: [
                                    SliverFillRemaining(
                                      hasScrollBody: false,
                                      child: _emptyStateFor(
                                        hasQueryOrCategory: hasQueryOrCategory,
                                        bookmarkedCount: bookmarkedCount,
                                      ),
                                    ),
                                  ],
                                )
                              : ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    24,
                                  ),
                                  children: [
                                    for (var sectionIndex = 0;
                                        sectionIndex < sections.length;
                                        sectionIndex++) ...[
                                      if (sectionIndex > 0)
                                        const SizedBox(height: 12),
                                      _SectionHeader(
                                        status: sections[sectionIndex].status,
                                        count: sections[sectionIndex]
                                            .topics
                                            .length,
                                      ),
                                      const SizedBox(height: 10),
                                      for (final topic
                                          in sections[sectionIndex].topics)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 12,
                                          ),
                                          child: _TopicCard(
                                            topic: topic,
                                            topicKey: _topicKeyFor(topic),
                                            appState: widget.appState,
                                            onTap: () {
                                              final callback =
                                                  widget.onTopicTap;
                                              if (callback != null) {
                                                callback(topic);
                                                return;
                                              }
                                              Navigator.of(context).push(
                                                MaterialPageRoute<void>(
                                                  builder: (_) =>
                                                      TopicDetailScreen(
                                                        topic: topic,
                                                        appState:
                                                            widget.appState,
                                                        topicKey: _topicKeyFor(
                                                          topic,
                                                        ),
                                                      ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                    ],
                                  ],
                                ),
                        ),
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

Map<String, bool> _checklistForTopic(
  DrillTopic topic,
  int topicKey,
  AppState appState,
) {
  final saved = appState.checklistProgress[topicKey] ?? const <String, bool>{};
  return {
    for (final item in sampleChecklists)
      if (item.topicId == topic.id) item.id: saved[item.id] ?? item.isDone,
  };
}

class _TopicSection {
  const _TopicSection({required this.status, required this.topics});

  final String status;
  final List<DrillTopic> topics;
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.status, required this.count});

  final String status;
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = progressStatusColor(status);
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$status ($count)',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 1, color: AppColors.border)),
      ],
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
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  id: 'total',
                  label: 'Total',
                  value: total,
                  color: AppColors.textPrimary,
                ),
              ),
              Expanded(
                child: _SummaryMetric(
                  id: 'bookmarked',
                  label: 'Bookmarked',
                  value: bookmarked,
                  color: AppColors.warning,
                ),
              ),
              Expanded(
                child: _SummaryMetric(
                  id: 'inProgress',
                  label: 'In Progress',
                  value: inProgress,
                  color: AppColors.primaryLight,
                ),
              ),
              Expanded(
                child: _SummaryMetric(
                  id: 'completed',
                  label: 'Completed',
                  value: completed,
                  color: AppColors.safe,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.task_alt_rounded,
                size: 16,
                color: AppColors.safe,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$completed of $total drills completed',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.id,
    required this.label,
    required this.value,
    required this.color,
  });

  final String id;
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          key: ValueKey('summary-$id-value'),
          style: textTheme.titleLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            key: ValueKey('summary-$id-label'),
            maxLines: 1,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: selected ? AppColors.primaryLight : AppColors.border,
      ),
      labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: selected ? AppColors.textPrimary : AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(
                icon,
                size: 36,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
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

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final checklist = _checklistForTopic(topic, topicKey, appState);
    final progress = {topicKey: checklist};
    final status = getTopicStatus(topicKey, progress);
    final percentage = getCompletionPercentage(topicKey, progress);
    final statusColor = progressStatusColor(status);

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
                  BookmarkButton(appState: appState, topicKey: topicKey),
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
                  StatusBadge(status: status),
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


