import 'package:material_ui/material_ui.dart';

import '../data/sample_checklists.dart';
import '../data/sample_topics.dart';
import '../models/drill_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';
import 'topic_detail_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    final categories = _categories;
    final filteredTopics = _filteredTopics;
    final hasQuery = _searchController.text.isNotEmpty;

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
                    label: 'All',
                    selected: _selectedCategory == null,
                    onSelected: () => setState(() => _selectedCategory = null),
                  ),
                  for (final category in categories) ...[
                    const SizedBox(width: 8),
                    _CategoryChip(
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
              child: filteredTopics.isEmpty
                  ? const _EmptySearchState()
                  : ListenableBuilder(
                      listenable: widget.appState,
                      builder: (context, _) {
                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          itemCount: filteredTopics.length,
                          itemBuilder: (context, index) {
                            final topic = filteredTopics[index];
                            final topicKey = _topicKeyFor(topic, index);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _TopicCard(
                                topic: topic,
                                topicKey: topicKey,
                                appState: widget.appState,
                                onTap: () {
                                  final callback = widget.onTopicTap;
                                  if (callback != null) {
                                    callback(topic);
                                    return;
                                  }
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => TopicDetailScreen(
                                        topic: topic,
                                        appState: widget.appState,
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
          ],
        ),
      ),
    );
  }
}

int _topicKeyFor(DrillTopic topic, int index) {
  final sampleIndex = sampleTopics.indexWhere((item) => item.id == topic.id);
  return (sampleIndex >= 0 ? sampleIndex : index) + 1;
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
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

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState();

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
              child: const Icon(
                Icons.search_off_rounded,
                size: 36,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No drills match your search',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try a different keyword or category.',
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
