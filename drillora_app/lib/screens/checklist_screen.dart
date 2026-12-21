import 'package:material_ui/material_ui.dart';

import '../data/sample_checklists.dart';
import '../models/checklist_item.dart';
import '../models/drill_topic.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/progress.dart';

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

        return Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            title: Text(topic.title),
          ),
          body: SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.checklist, color: AppTheme.primary),
                      const SizedBox(width: 12),
                      Text(
                        formatProgress(topic.id, items),
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (BuildContext context, int index) {
                      final ChecklistItem item = items[index];
                      return CheckboxListTile(
                        value: item.isDone,
                        title: Text(
                          item.label,
                          style: const TextStyle(color: AppTheme.textPrimary),
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: AppTheme.primary,
                        onChanged: (_) {
                          state.toggleChecklistItem(topicId, item.id);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
