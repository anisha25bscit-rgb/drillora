import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../state/app_state.dart';

class StorageService {
  StorageService(this._prefs);

  static const String bookmarksKey = 'drillora_bookmarks';
  static const String checklistsKey = 'drillora_checklists';

  final SharedPreferences _prefs;
  AppState? _boundState;
  void Function()? _listener;

  static Future<StorageService> create() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  Future<AppState> load() async {
    final AppState state = AppState();
    state.bookmarkedTopicIds.addAll(_readBookmarks());
    state.checklistProgress.addAll(_readChecklists());
    return state;
  }

  Future<AppState> loadAndBind() async {
    final AppState state = await load();
    bind(state);
    return state;
  }

  void bind(AppState state) {
    unbind();
    _boundState = state;
    _listener = () {
      save(state);
    };
    state.addListener(_listener!);
  }

  void unbind() {
    final AppState? state = _boundState;
    final void Function()? listener = _listener;
    if (state != null && listener != null) {
      state.removeListener(listener);
    }
    _boundState = null;
    _listener = null;
  }

  Future<void> save(AppState state) async {
    final Map<String, Map<String, bool>> encodedChecklists =
        <String, Map<String, bool>>{};
    for (final MapEntry<int, Map<String, bool>> entry
        in state.checklistProgress.entries) {
      encodedChecklists[entry.key.toString()] = entry.value;
    }

    await _prefs.setStringList(
      bookmarksKey,
      state.bookmarkedTopicIds.map((int id) => id.toString()).toList(),
    );
    await _prefs.setString(checklistsKey, jsonEncode(encodedChecklists));
  }

  Set<int> _readBookmarks() {
    try {
      final List<String>? stored = _prefs.getStringList(bookmarksKey);
      if (stored == null) {
        return <int>{};
      }
      return stored.map(int.tryParse).whereType<int>().toSet();
    } catch (_) {
      return <int>{};
    }
  }

  Map<int, Map<String, bool>> _readChecklists() {
    try {
      final String? raw = _prefs.getString(checklistsKey);
      if (raw == null || raw.isEmpty) {
        return <int, Map<String, bool>>{};
      }

      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return <int, Map<String, bool>>{};
      }

      final Map<int, Map<String, bool>> result = <int, Map<String, bool>>{};
      for (final Object? key in decoded.keys) {
        final int? topicId = int.tryParse(key.toString());
        final Object? value = decoded[key];
        if (topicId == null || value is! Map) {
          continue;
        }

        final Map<String, bool> items = <String, bool>{};
        for (final Object? itemKey in value.keys) {
          final Object? itemValue = value[itemKey];
          if (itemValue is bool) {
            items[itemKey.toString()] = itemValue;
          }
        }
        result[topicId] = items;
      }
      return result;
    } catch (_) {
      return <int, Map<String, bool>>{};
    }
  }
}
