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
}
