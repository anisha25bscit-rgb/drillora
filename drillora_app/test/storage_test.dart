import 'package:drillora_app/utils/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('loads empty state when nothing is stored', () async {
    final state = await AppStorage.loadAppState();

    expect(state.bookmarkedTopicIds, isEmpty);
    expect(state.checklistProgress, isEmpty);
  });

  test('loads stored bookmarks and checklist progress', () async {
    SharedPreferences.setMockInitialValues({
      AppStorage.bookmarksKey: '[2,5]',
      AppStorage.checklistsKey: '{"3":{"a":true,"b":false}}',
    });

    final state = await AppStorage.loadAppState();

    expect(state.isBookmarked(2), isTrue);
    expect(state.isBookmarked(5), isTrue);
    expect(state.checklistProgress[3], {'a': true, 'b': false});
  });

  test('saves bookmarks and checklist progress on change', () async {
    final state = await AppStorage.loadAppState();

    state.toggleBookmark(1);
    state.toggleChecklistItem(1, 'step-1');
    state.toggleChecklistItem(1, 'step-1');
    state.toggleChecklistItem(1, 'step-2');
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AppStorage.bookmarksKey), '[1]');
    expect(
      prefs.getString(AppStorage.checklistsKey),
      '{"1":{"step-1":false,"step-2":true}}',
    );
  });

  test('ignores corrupt and malformed stored data', () async {
    SharedPreferences.setMockInitialValues({
      AppStorage.bookmarksKey: '{not json',
      AppStorage.checklistsKey:
          '{"x":{"a":true},"2":"bad","4":{"ok":true,"bad":"yes"}}',
    });

    final state = await AppStorage.loadAppState();

    expect(state.bookmarkedTopicIds, isEmpty);
    expect(state.checklistProgress[2], isNull);
    expect(state.checklistProgress[4], {'ok': true});
  });
}
