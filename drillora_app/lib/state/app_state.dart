import 'package:flutter/foundation.dart';

class AppState extends ChangeNotifier {
  final Set<int> bookmarkedTopicIds = <int>{};
  final Map<int, Map<String, bool>> checklistProgress =
      <int, Map<String, bool>>{};

  bool isBookmarked(int topicId) => bookmarkedTopicIds.contains(topicId);

  void toggleBookmark(int topicId) {
    if (!bookmarkedTopicIds.add(topicId)) {
      bookmarkedTopicIds.remove(topicId);
    }
    notifyListeners();
  }

  bool isChecklistItemDone(int topicId, String itemId) =>
      checklistProgress[topicId]?[itemId] ?? false;

  void toggleChecklistItem(int topicId, String itemId) {
    final Map<String, bool> progress =
        checklistProgress.putIfAbsent(topicId, () => <String, bool>{});
    progress[itemId] = !isChecklistItemDone(topicId, itemId);
    notifyListeners();
  }

  void setAllChecklistItems(
    int topicId,
    Iterable<String> itemIds, {
    required bool isDone,
  }) {
    final Map<String, bool> progress =
        checklistProgress.putIfAbsent(topicId, () => <String, bool>{});
    for (final String itemId in itemIds) {
      progress[itemId] = isDone;
    }
    notifyListeners();
  }

  Map<String, bool> getTopicProgress(int topicId) => Map<String, bool>.from(
        checklistProgress[topicId] ?? const <String, bool>{},
      );

  double getTopicCompletion(int topicId) {
    final Map<String, bool> progress =
        checklistProgress[topicId] ?? const <String, bool>{};
    if (progress.isEmpty) {
      return 0;
    }
    return progress.values.where((bool done) => done).length / progress.length;
  }
}
