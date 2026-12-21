import '../models/checklist_item.dart';

int getCompletedCount(Object topicId, List<ChecklistItem> checklist) {
  final String id = topicId.toString();
  return checklist
      .where((ChecklistItem item) => item.topicId == id && item.isDone)
      .length;
}

double getCompletionPercentage(Object topicId, List<ChecklistItem> checklist) {
  final int total = _getTopicItemCount(topicId, checklist);
  if (total == 0) {
    return 0;
  }
  return getCompletedCount(topicId, checklist) / total * 100;
}

String formatProgress(Object topicId, List<ChecklistItem> checklist) {
  final int completed = getCompletedCount(topicId, checklist);
  final int total = _getTopicItemCount(topicId, checklist);
  final int percentage = getCompletionPercentage(topicId, checklist).round();
  return '$completed/$total ($percentage%)';
}

String getTopicStatus(Object topicId, List<ChecklistItem> checklist) {
  final int completed = getCompletedCount(topicId, checklist);
  final int total = _getTopicItemCount(topicId, checklist);
  if (total == 0 || completed == 0) {
    return 'Not Started';
  }
  if (completed == total) {
    return 'Completed';
  }
  return 'In Progress';
}

int _getTopicItemCount(Object topicId, List<ChecklistItem> checklist) {
  final String id = topicId.toString();
  return checklist.where((ChecklistItem item) => item.topicId == id).length;
}
