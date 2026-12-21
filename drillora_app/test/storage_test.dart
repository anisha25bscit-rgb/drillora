import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:drillora_app/state/app_state.dart';
import 'package:drillora_app/utils/storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('loads stored bookmarks and checklist progress', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageService.bookmarksKey: <String>['1', 'bad', '3'],
      StorageService.checklistsKey:
          '{"1":{"step-1":true,"step-2":false},"bad":{"x":true}}',
    });

    final StorageService storage = await StorageService.create();
    final AppState state = await storage.load();

    expect(state.bookmarkedTopicIds, <int>{1, 3});
    expect(state.getTopicProgress(1), <String, bool>{
      'step-1': true,
      'step-2': false,
    });
    expect(state.checklistProgress.length, 1);
  });

  test('missing and corrupt data load as empty', () async {
    final StorageService empty = await StorageService.create();
    final AppState emptyState = await empty.load();
    expect(emptyState.bookmarkedTopicIds, isEmpty);
    expect(emptyState.checklistProgress, isEmpty);

    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageService.bookmarksKey: 'not-a-list',
      StorageService.checklistsKey: '{broken json',
    });
    final StorageService corrupt = await StorageService.create();
    final AppState state = await corrupt.load();
    expect(state.bookmarkedTopicIds, isEmpty);
    expect(state.checklistProgress, isEmpty);
  });

  test('saves on change', () async {
    final StorageService storage = await StorageService.create();
    final AppState state = await storage.loadAndBind();

    state.toggleBookmark(7);
    state.toggleChecklistItem(7, 'step-1');
    await Future<void>.delayed(const Duration(milliseconds: 20));

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(StorageService.bookmarksKey), <String>['7']);
    final Object? saved = jsonDecode(prefs.getString(StorageService.checklistsKey)!);
    expect(saved, <String, dynamic>{'7': <String, dynamic>{'step-1': true}});
    storage.unbind();
  });
}
