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

  bool isChecklistItemDone(int topicId, String itemId) {
    return checklistProgress[topicId]?[itemId] ?? false;
  }

  void toggleChecklistItem(int topicId, String itemId) {
    final topicProgress = checklistProgress.putIfAbsent(
      topicId,
      () => <String, bool>{},
    );
    topicProgress[itemId] = !(topicProgress[itemId] ?? false);
    notifyListeners();
  }

  void setChecklistItem(int topicId, String itemId, bool isDone) {
    final topicProgress = checklistProgress.putIfAbsent(
      topicId,
      () => <String, bool>{},
    );
    if (topicProgress[itemId] == isDone) {
      return;
    }
    topicProgress[itemId] = isDone;
    notifyListeners();
  }

  void setChecklistItems(
    Iterable<({int topicKey, String itemId})> items,
    bool isDone,
  ) {
    var changed = false;
    for (final item in items) {
      if (checklistProgress[item.topicKey]?[item.itemId] == isDone) {
        continue;
      }
      final topicProgress = checklistProgress.putIfAbsent(
        item.topicKey,
        () => <String, bool>{},
      );
      if (topicProgress[item.itemId] != isDone) {
        topicProgress[item.itemId] = isDone;
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }

  double getTopicProgress(int topicId) {
    final topicProgress = checklistProgress[topicId];
    if (topicProgress == null || topicProgress.isEmpty) {
      return 0;
    }
    final completed = topicProgress.values.where((done) => done).length;
    return completed / topicProgress.length;
  }
}
