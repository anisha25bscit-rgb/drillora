import 'package:flutter_test/flutter_test.dart';

import 'package:drillora_app/models/checklist_item.dart';
import 'package:drillora_app/state/app_state.dart';
import 'package:drillora_app/utils/progress.dart';

const List<ChecklistItem> _mockChecklist = <ChecklistItem>[
  ChecklistItem(id: 'fire-01', topicId: 'fire', label: 'Map exits'),
  ChecklistItem(id: 'fire-02', topicId: 'fire', label: 'Test alarms'),
  ChecklistItem(id: 'fire-03', topicId: 'fire', label: 'Check extinguisher'),
  ChecklistItem(id: 'flood-01', topicId: 'flood', label: 'Wear boots'),
  ChecklistItem(id: 'flood-02', topicId: 'flood', label: 'Turn off power'),
  ChecklistItem(
    id: 'medical-01',
    topicId: 'medical-emergency',
    label: 'Check scene',
  ),
  ChecklistItem(id: 'numeric-01', topicId: '7', label: 'Numeric one'),
  ChecklistItem(id: 'numeric-02', topicId: '7', label: 'Numeric two'),
];

List<ChecklistItem> _itemsFor(
  AppState state,
  int stateTopicId,
  String topicId,
  List<ChecklistItem> base,
) {
  final Map<String, bool> progress = state.getTopicProgress(stateTopicId);
  return base
      .where((ChecklistItem item) => item.topicId == topicId)
      .map(
        (ChecklistItem item) =>
            item.copyWith(isDone: progress[item.id] ?? item.isDone),
      )
      .toList();
}

void main() {
  group('getCompletedCount', () {
    test('counts only completed items for the requested topic', () {
      final AppState state = AppState();
      state.toggleChecklistItem(0, 'fire-01');
      state.toggleChecklistItem(0, 'fire-02');
      final List<ChecklistItem> fireItems = _itemsFor(
        state,
        0,
        'fire',
        _mockChecklist,
      );

      expect(getCompletedCount('fire', fireItems), 2);
      expect(getCompletedCount('flood', fireItems), 0);
      expect(getCompletedCount('missing', _mockChecklist), 0);
    });

    test('ignores completed items belonging to other topics', () {
      const List<ChecklistItem> mixed = <ChecklistItem>[
        ChecklistItem(id: 'a', topicId: 'fire', label: 'A', isDone: true),
        ChecklistItem(id: 'b', topicId: 'fire', label: 'B'),
        ChecklistItem(id: 'c', topicId: 'flood', label: 'C', isDone: true),
      ];

      expect(getCompletedCount('fire', mixed), 1);
      expect(getCompletedCount('flood', mixed), 1);
    });

    test('supports numeric topic ids and empty checklists', () {
      final AppState state = AppState();
      state.setAllChecklistItems(
        7,
        <String>['numeric-01', 'numeric-02'],
        isDone: true,
      );
      final List<ChecklistItem> numericItems = _itemsFor(
        state,
        7,
        '7',
        _mockChecklist,
      );

      expect(getCompletedCount(7, numericItems), 2);
      expect(getCompletedCount(7, const <ChecklistItem>[]), 0);
    });
  });

  group('getCompletionPercentage', () {
    test('tracks partial and full completion through app state', () {
      final AppState state = AppState();

      expect(
        getCompletionPercentage(
          'fire',
          _itemsFor(state, 0, 'fire', _mockChecklist),
        ),
        0,
      );

      state.toggleChecklistItem(0, 'fire-01');
      expect(
        getCompletionPercentage(
          'fire',
          _itemsFor(state, 0, 'fire', _mockChecklist),
        ),
        closeTo(33.33, 0.01),
      );

      state.toggleChecklistItem(0, 'fire-02');
      expect(
        getCompletionPercentage(
          'fire',
          _itemsFor(state, 0, 'fire', _mockChecklist),
        ),
        closeTo(66.67, 0.01),
      );

      state.toggleChecklistItem(0, 'fire-03');
      expect(
        getCompletionPercentage(
          'fire',
          _itemsFor(state, 0, 'fire', _mockChecklist),
        ),
        100,
      );
    });

    test('returns zero for unknown topics and empty checklists', () {
      expect(getCompletionPercentage('missing', _mockChecklist), 0);
      expect(
        getCompletionPercentage('fire', const <ChecklistItem>[]),
        0,
      );
    });

    test('matches AppState completion when all items are tracked', () {
      final AppState state = AppState();
      state.setAllChecklistItems(
        0,
        <String>['fire-01', 'fire-02', 'fire-03'],
        isDone: false,
      );
      state.toggleChecklistItem(0, 'fire-02');
      final List<ChecklistItem> items = _itemsFor(
        state,
        0,
        'fire',
        _mockChecklist,
      );

      expect(
        getCompletionPercentage('fire', items),
        closeTo(state.getTopicCompletion(0) * 100, 0.0001),
      );
      expect(getCompletionPercentage('fire', items), closeTo(33.333, 0.01));
    });

    test('returns fifty percent for numeric topic ids', () {
      final AppState state = AppState();
      state.toggleChecklistItem(7, 'numeric-01');
      final List<ChecklistItem> items = _itemsFor(
        state,
        7,
        '7',
        _mockChecklist,
      );

      expect(getCompletionPercentage(7, items), 50);
    });
  });

  group('formatProgress', () {
    test('formats completed count and percentage through app state', () {
      final AppState state = AppState();

      expect(
        formatProgress('fire', _itemsFor(state, 0, 'fire', _mockChecklist)),
        '0/3 (0%)',
      );

      state.toggleChecklistItem(0, 'fire-01');
      expect(
        formatProgress('fire', _itemsFor(state, 0, 'fire', _mockChecklist)),
        '1/3 (33%)',
      );

      state.toggleChecklistItem(0, 'fire-02');
      expect(
        formatProgress('fire', _itemsFor(state, 0, 'fire', _mockChecklist)),
        '2/3 (67%)',
      );

      state.toggleChecklistItem(0, 'fire-03');
      expect(
        formatProgress('fire', _itemsFor(state, 0, 'fire', _mockChecklist)),
        '3/3 (100%)',
      );

      state.setAllChecklistItems(
        0,
        <String>['fire-01', 'fire-02', 'fire-03'],
        isDone: false,
      );
      expect(
        formatProgress('fire', _itemsFor(state, 0, 'fire', _mockChecklist)),
        '0/3 (0%)',
      );
    });

    test('rounds percentages for non-integer results', () {
      const List<ChecklistItem> sixItems = <ChecklistItem>[
        ChecklistItem(id: 'one', topicId: 'six', label: 'One', isDone: true),
        ChecklistItem(id: 'two', topicId: 'six', label: 'Two'),
        ChecklistItem(id: 'three', topicId: 'six', label: 'Three'),
        ChecklistItem(id: 'four', topicId: 'six', label: 'Four'),
        ChecklistItem(id: 'five', topicId: 'six', label: 'Five'),
        ChecklistItem(id: 'six', topicId: 'six', label: 'Six'),
      ];

      expect(formatProgress('six', sixItems), '1/6 (17%)');
    });

    test('formats missing topics and empty checklists as zero', () {
      expect(formatProgress('missing', _mockChecklist), '0/0 (0%)');
      expect(formatProgress('fire', const <ChecklistItem>[]), '0/0 (0%)');
    });

    test('formats numeric topic ids', () {
      final AppState state = AppState();
      state.toggleChecklistItem(7, 'numeric-01');

      expect(
        formatProgress(7, _itemsFor(state, 7, '7', _mockChecklist)),
        '1/2 (50%)',
      );
    });
  });

  group('getTopicStatus', () {
    test('transitions through all statuses with app state', () {
      final AppState state = AppState();

      expect(
        getTopicStatus('fire', _itemsFor(state, 0, 'fire', _mockChecklist)),
        'Not Started',
      );

      state.toggleChecklistItem(0, 'fire-01');
      expect(
        getTopicStatus('fire', _itemsFor(state, 0, 'fire', _mockChecklist)),
        'In Progress',
      );

      state.setAllChecklistItems(
        0,
        <String>['fire-01', 'fire-02', 'fire-03'],
        isDone: true,
      );
      expect(
        getTopicStatus('fire', _itemsFor(state, 0, 'fire', _mockChecklist)),
        'Completed',
      );

      state.setAllChecklistItems(
        0,
        <String>['fire-01', 'fire-02', 'fire-03'],
        isDone: false,
      );
      expect(
        getTopicStatus('fire', _itemsFor(state, 0, 'fire', _mockChecklist)),
        'Not Started',
      );
    });

    test('treats empty and unknown topics as Not Started', () {
      expect(getTopicStatus('fire', const <ChecklistItem>[]), 'Not Started');
      expect(getTopicStatus('missing', _mockChecklist), 'Not Started');
    });

    test('uses app state values over base checklist flags', () {
      const List<ChecklistItem> base = <ChecklistItem>[
        ChecklistItem(
          id: 'legacy',
          topicId: 'fire',
          label: 'Legacy',
          isDone: true,
        ),
      ];
      final AppState state = AppState();
      state.setAllChecklistItems(0, <String>['legacy'], isDone: false);
      final List<ChecklistItem> items = _itemsFor(state, 0, 'fire', base);

      expect(items.single.isDone, false);
      expect(getCompletedCount('fire', items), 0);
      expect(getCompletionPercentage('fire', items), 0);
      expect(formatProgress('fire', items), '0/1 (0%)');
      expect(getTopicStatus('fire', items), 'Not Started');
    });

    test('handles numeric topic ids', () {
      final AppState state = AppState();
      state.toggleChecklistItem(7, 'numeric-01');

      expect(
        getTopicStatus(7, _itemsFor(state, 7, '7', _mockChecklist)),
        'In Progress',
      );
    });
  });
}
