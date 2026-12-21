import 'package:flutter_test/flutter_test.dart';

import 'package:drillora_app/state/app_state.dart';

void main() {
  test('bookmarks and checklist progress toggle', () {
    final AppState state = AppState();
    int notifications = 0;
    state.addListener(() => notifications++);

    expect(state.isBookmarked(1), false);
    state.toggleBookmark(1);
    expect(state.isBookmarked(1), true);
    expect(state.bookmarkedTopicIds, <int>{1});
    state.toggleBookmark(1);
    expect(state.isBookmarked(1), false);

    state.toggleChecklistItem(1, 'step-1');
    expect(state.getTopicProgress(1), <String, bool>{'step-1': true});
    expect(state.getTopicCompletion(1), 1);
    state.toggleChecklistItem(1, 'step-2');
    expect(state.getTopicCompletion(1), 1);
    state.toggleChecklistItem(1, 'step-1');
    expect(state.getTopicProgress(1), <String, bool>{
      'step-1': false,
      'step-2': true,
    });
    expect(state.getTopicCompletion(1), 0.5);
    expect(notifications, 5);
  });
}
