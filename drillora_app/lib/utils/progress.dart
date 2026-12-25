int getCompletedCount(int topicId, Map<int, Map<String, bool>> checklist) {
  final items = checklist[topicId];
  if (items == null) {
    return 0;
  }
  return items.values.where((isDone) => isDone).length;
}

int getTotalCount(int topicId, Map<int, Map<String, bool>> checklist) {
  return checklist[topicId]?.length ?? 0;
}

double getCompletionPercentage(
  int topicId,
  Map<int, Map<String, bool>> checklist,
) {
  final total = getTotalCount(topicId, checklist);
  if (total == 0) {
    return 0;
  }
  return (getCompletedCount(topicId, checklist) / total) * 100;
}

String formatProgress(int topicId, Map<int, Map<String, bool>> checklist) {
  final completed = getCompletedCount(topicId, checklist);
  final total = getTotalCount(topicId, checklist);
  return '$completed/$total completed';
}

String getTopicStatus(int topicId, Map<int, Map<String, bool>> checklist) {
  final completed = getCompletedCount(topicId, checklist);
  final total = getTotalCount(topicId, checklist);
  if (total == 0 || completed == 0) {
    return 'Not Started';
  }
  if (completed >= total) {
    return 'Completed';
  }
  return 'In Progress';
}
