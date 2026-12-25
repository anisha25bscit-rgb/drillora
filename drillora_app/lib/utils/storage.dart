import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../state/app_state.dart';

class AppStorage {
  AppStorage._();

  static const String bookmarksKey = 'drillora_bookmarks';
  static const String checklistsKey = 'drillora_checklists';

  static Future<AppState> loadAppState() async {
    final state = AppState();
    await loadInto(state);
    attach(state);
    return state;
  }

  static Future<void> loadInto(AppState state) async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = _decodeBookmarks(prefs.getString(bookmarksKey));
    final checklists = _decodeChecklists(prefs.getString(checklistsKey));

    state.bookmarkedTopicIds
      ..clear()
      ..addAll(bookmarks);
    state.checklistProgress
      ..clear()
      ..addAll(checklists);
  }

  static void attach(AppState state) {
    state.addListener(() {
      save(state);
    });
  }

  static Future<void> save(AppState state) async {
    await saveBookmarks(state.bookmarkedTopicIds);
    await saveChecklists(state.checklistProgress);
  }

  static Future<void> saveBookmarks(Set<int> bookmarkedTopicIds) async {
    final prefs = await SharedPreferences.getInstance();
    final sorted = bookmarkedTopicIds.toList()..sort();
    await prefs.setString(bookmarksKey, jsonEncode(sorted));
  }

  static Future<void> saveChecklists(
    Map<int, Map<String, bool>> checklistProgress,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = <String, Map<String, bool>>{
      for (final entry in checklistProgress.entries)
        entry.key.toString(): entry.value,
    };
    await prefs.setString(checklistsKey, jsonEncode(encoded));
  }

  static Set<int> _decodeBookmarks(String? raw) {
    if (raw == null || raw.isEmpty) {
      return <int>{};
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return <int>{};
      }
      final result = <int>{};
      for (final entry in decoded) {
        if (entry is int) {
          result.add(entry);
        } else if (entry is String) {
          final parsed = int.tryParse(entry);
          if (parsed != null) {
            result.add(parsed);
          }
        }
      }
      return result;
    } catch (_) {
      return <int>{};
    }
  }

  static Map<int, Map<String, bool>> _decodeChecklists(String? raw) {
    if (raw == null || raw.isEmpty) {
      return <int, Map<String, bool>>{};
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return <int, Map<String, bool>>{};
      }
      final result = <int, Map<String, bool>>{};
      decoded.forEach((topicKey, items) {
        final topicId = int.tryParse(topicKey.toString());
        if (topicId == null || items is! Map) {
          return;
        }
        final parsedItems = <String, bool>{};
        items.forEach((itemKey, done) {
          if (done is bool) {
            parsedItems[itemKey.toString()] = done;
          }
        });
        result[topicId] = parsedItems;
      });
      return result;
    } catch (_) {
      return <int, Map<String, bool>>{};
    }
  }
}
