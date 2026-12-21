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
                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (BuildContext context, int index) {
                      final DrillTopic topic = filtered[index];
                      return _TopicCard(
                        topic: topic,
                        topicId: widget.topics.indexOf(topic),
                        checklist: widget.checklist,
                        state: widget.state,
                        onTap: widget.onTopicTap,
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
