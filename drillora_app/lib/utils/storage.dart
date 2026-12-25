import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../state/app_state.dart';

class AppStorage {
  AppStorage._();

  static const String bookmarksKey = 'drillora_bookmarks';
  static const String checklistsKey = 'drillora_checklists';
  static Future<void>? _pendingWrite;

  static Future<void> _enqueue(Future<void> Function() action) {
    final previous = _pendingWrite;
    final next = (previous ?? Future<void>.value()).then((_) async {
      try {
        await action();
      } catch (_) {}
    });
    _pendingWrite = next;
    next.whenComplete(() {
      if (identical(_pendingWrite, next)) {
        _pendingWrite = null;
      }
    });
    return next;
  }

  static Future<AppState> loadAppState() async {
    final state = AppState();
    await loadInto(state);
    attach(state);
    return state;
  }

  static Future<void> loadInto(AppState state) async {
    try {
      final pending = _pendingWrite;
      if (pending != null) {
        await pending;
      }
      final prefs = await SharedPreferences.getInstance();
      final bookmarks = _decodeBookmarks(prefs.getString(bookmarksKey));
      final checklists = _decodeChecklists(
        prefs.getString(checklistsKey),
      );

      state.bookmarkedTopicIds
        ..clear()
        ..addAll(bookmarks);
      state.checklistProgress
        ..clear()
        ..addAll(checklists);
    } catch (_) {}
  }

  static void attach(AppState state) {
    state.addListener(() {
      save(state);
    });
  }

  static Future<void> save(AppState state) {
    final bookmarks = Set<int>.from(state.bookmarkedTopicIds);
    final checklists = _snapshotChecklists(state.checklistProgress);
    return _enqueue(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(bookmarksKey, _encodeBookmarks(bookmarks));
      await prefs.setString(checklistsKey, _encodeChecklists(checklists));
    });
  }

  static Future<void> saveBookmarks(Set<int> bookmarkedTopicIds) {
    final snapshot = Set<int>.from(bookmarkedTopicIds);
    return _enqueue(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(bookmarksKey, _encodeBookmarks(snapshot));
    });
  }

  static Future<void> saveChecklists(
    Map<int, Map<String, bool>> checklistProgress,
  ) {
    final snapshot = _snapshotChecklists(checklistProgress);
    return _enqueue(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(checklistsKey, _encodeChecklists(snapshot));
    });
  }

  static Map<int, Map<String, bool>> _snapshotChecklists(
    Map<int, Map<String, bool>> checklistProgress,
  ) {
    return {
      for (final entry in checklistProgress.entries)
        entry.key: Map<String, bool>.from(entry.value),
    };
  }

  static String _encodeBookmarks(Set<int> bookmarkedTopicIds) {
    final sorted = bookmarkedTopicIds.toList()..sort();
    return jsonEncode(sorted);
  }

  static String _encodeChecklists(Map<int, Map<String, bool>> checklistProgress) {
    final encoded = <String, Map<String, bool>>{
      for (final entry in checklistProgress.entries)
        entry.key.toString(): entry.value,
    };
    return jsonEncode(encoded);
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
