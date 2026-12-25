import 'package:drillora_app/state/app_state.dart';
import 'package:drillora_app/utils/progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('progress utilities', () {
    test('handles a topic with no checklist data', () {
      final checklist = <int, Map<String, bool>>{};

      expect(getCompletedCount(1, checklist), 0);
      expect(getTotalCount(1, checklist), 0);
      expect(getCompletionPercentage(1, checklist), 0);
      expect(formatProgress(1, checklist), '0/0 completed');
      expect(getTopicStatus(1, checklist), 'Not Started');
    });

    test('handles a topic with no completed items', () {
      final checklist = {
        1: {'a': false, 'b': false},
      };

      expect(getCompletedCount(1, checklist), 0);
      expect(getTotalCount(1, checklist), 2);
      expect(getCompletionPercentage(1, checklist), 0);
      expect(formatProgress(1, checklist), '0/2 completed');
      expect(getTopicStatus(1, checklist), 'Not Started');
    });

    test('handles a partially completed topic', () {
      final checklist = {
        1: {'a': true, 'b': false, 'c': false},
      };

      expect(getCompletedCount(1, checklist), 1);
      expect(getTotalCount(1, checklist), 3);
      expect(getCompletionPercentage(1, checklist), closeTo(33.33, 0.01));
      expect(formatProgress(1, checklist), '1/3 completed');
      expect(getTopicStatus(1, checklist), 'In Progress');
    });

    test('handles a fully completed topic', () {
      final checklist = {
        1: {'a': true, 'b': true},
      };

      expect(getCompletedCount(1, checklist), 2);
      expect(getTotalCount(1, checklist), 2);
      expect(getCompletionPercentage(1, checklist), 100);
      expect(formatProgress(1, checklist), '2/2 completed');
      expect(getTopicStatus(1, checklist), 'Completed');
    });

    test('only reads data for the requested topic', () {
      final checklist = {
        1: {'a': true},
        2: {'b': false, 'c': true},
      };

      expect(getCompletedCount(1, checklist), 1);
      expect(getTopicStatus(1, checklist), 'Completed');
      expect(getCompletedCount(2, checklist), 1);
      expect(getCompletionPercentage(2, checklist), 50);
      expect(getTopicStatus(2, checklist), 'In Progress');
    });
  });

  group('progress utilities with AppState', () {
    test('reflects partial and complete checklist updates', () {
      final appState = AppState();
      final items = <({int topicKey, String itemId})>[
        (topicKey: 1, itemId: 'step-1'),
        (topicKey: 1, itemId: 'step-2'),
        (topicKey: 1, itemId: 'step-3'),
        (topicKey: 1, itemId: 'step-4'),
      ];
      appState.setChecklistItems(items, false);
      appState.setChecklistItem(1, 'step-1', true);

      expect(getCompletedCount(1, appState.checklistProgress), 1);
      expect(getCompletionPercentage(1, appState.checklistProgress), 25);
      expect(formatProgress(1, appState.checklistProgress), '1/4 completed');
      expect(getTopicStatus(1, appState.checklistProgress), 'In Progress');

      appState.setChecklistItems(items, true);

      expect(getCompletedCount(1, appState.checklistProgress), 4);
      expect(getCompletionPercentage(1, appState.checklistProgress), 100);
      expect(formatProgress(1, appState.checklistProgress), '4/4 completed');
      expect(getTopicStatus(1, appState.checklistProgress), 'Completed');
    });

    test('reflects reset updates and isolated topic progress', () {
      final appState = AppState();
      final topicOneItems = <({int topicKey, String itemId})>[
        (topicKey: 1, itemId: 'earthquake-1'),
        (topicKey: 1, itemId: 'earthquake-2'),
      ];
      final topicTwoItems = <({int topicKey, String itemId})>[
        (topicKey: 2, itemId: 'fire-1'),
        (topicKey: 2, itemId: 'fire-2'),
      ];
      appState.setChecklistItems(topicOneItems, true);
      appState.setChecklistItems(topicTwoItems, true);
      appState.setChecklistItem(2, 'fire-2', false);

      expect(getTopicStatus(1, appState.checklistProgress), 'Completed');
      expect(getTopicStatus(2, appState.checklistProgress), 'In Progress');
      expect(
        formatProgress(2, appState.checklistProgress),
        '1/2 completed',
      );
      expect(getTopicStatus(3, appState.checklistProgress), 'Not Started');

      appState.setChecklistItems(topicOneItems, false);

      expect(getCompletedCount(1, appState.checklistProgress), 0);
      expect(getCompletionPercentage(1, appState.checklistProgress), 0);
      expect(formatProgress(1, appState.checklistProgress), '0/2 completed');
      expect(getTopicStatus(1, appState.checklistProgress), 'Not Started');
      expect(getTopicStatus(2, appState.checklistProgress), 'In Progress');
    });

    test('handles an empty checklist map from a fresh AppState', () {
      final appState = AppState();

      expect(getCompletedCount(1, appState.checklistProgress), 0);
      expect(getCompletionPercentage(1, appState.checklistProgress), 0);
      expect(formatProgress(1, appState.checklistProgress), '0/0 completed');
      expect(getTopicStatus(1, appState.checklistProgress), 'Not Started');
    });
  });
}
