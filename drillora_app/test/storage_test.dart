import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:drillora_app/state/app_state.dart';
import 'package:drillora_app/utils/storage.dart';

class _FailingPreferences implements SharedPreferences {
  @override
  List<String>? getStringList(String key) => throw StateError('read failed');

  @override
  String? getString(String key) => throw StateError('read failed');

  @override
  Future<bool> setStringList(String key, List<String> value) =>
      Future<bool>.error(StateError('write failed'));

  @override
  Future<bool> setString(String key, String value) =>
      Future<bool>.error(StateError('write failed'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _DelayedPreferences implements SharedPreferences {
  final Map<String, Object> values = <String, Object>{};
  final Completer<void> _releaseFirstChecklistWrite = Completer<void>();
  int _checklistWriteCount = 0;

  void releaseFirstChecklistWrite() {
    if (!_releaseFirstChecklistWrite.isCompleted) {
      _releaseFirstChecklistWrite.complete();
    }
  }

  @override
  String? getString(String key) => values[key] as String?;

  @override
  List<String>? getStringList(String key) =>
      (values[key] as List<String>?)?.toList();

  @override
  Future<bool> setStringList(String key, List<String> value) async {
    values[key] = List<String>.from(value);
    return true;
  }

  @override
  Future<bool> setString(String key, String value) async {
    _checklistWriteCount++;
    if (_checklistWriteCount == 1) {
      await _releaseFirstChecklistWrite.future;
    }
    values[key] = value;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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
    final Object? saved =
        jsonDecode(prefs.getString(StorageService.checklistsKey)!);
    expect(saved, <String, dynamic>{
      '7': <String, dynamic>{'step-1': true}
    });
    storage.unbind();
  });

  test('serializes writes so older state cannot overwrite a reset', () async {
    final _DelayedPreferences prefs = _DelayedPreferences();
    final StorageService storage = StorageService(prefs);
    final AppState state = AppState();

    state.setAllChecklistItems(1, <String>['step-1'], isDone: true);
    final Future<void> firstSave = storage.save(state);
    state.setAllChecklistItems(1, <String>['step-1'], isDone: false);
    final Future<void> secondSave = storage.save(state);

    await Future<void>.delayed(Duration.zero);
    prefs.releaseFirstChecklistWrite();
    await Future.wait(<Future<void>>[firstSave, secondSave]);

    final Object? saved = jsonDecode(
      prefs.getString(StorageService.checklistsKey)!,
    );
    expect(
      saved,
      <String, dynamic>{
        '1': <String, dynamic>{'step-1': false},
      },
    );
  });

  test('storage failures do not crash load or save', () async {
    final StorageService storage = StorageService(_FailingPreferences());
    final AppState state = await storage.load();
    expect(state.bookmarkedTopicIds, isEmpty);
    expect(state.checklistProgress, isEmpty);

    state.toggleBookmark(3);
    await expectLater(storage.save(state), completes);
  });
}
