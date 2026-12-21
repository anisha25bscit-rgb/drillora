import 'package:flutter_test/flutter_test.dart';

import 'package:drillora_app/models/checklist_item.dart';
import 'package:drillora_app/utils/progress.dart';

void main() {
  const List<ChecklistItem> items = <ChecklistItem>[
    ChecklistItem(id: 'a', topicId: 'fire', label: 'A', isDone: true),
    ChecklistItem(id: 'b', topicId: 'fire', label: 'B', isDone: true),
    ChecklistItem(id: 'c', topicId: 'fire', label: 'C'),
    ChecklistItem(id: 'd', topicId: 'flood', label: 'D', isDone: true),
  ];

  test('counts and formats progress for a topic', () {
    expect(getCompletedCount('fire', items), 2);
    expect(getCompletionPercentage('fire', items), closeTo(66.67, 0.01));
    expect(formatProgress('fire', items), '2/3 (67%)');
    expect(getTopicStatus('fire', items), 'In Progress');
  });

  test('reports completed, not started and numeric topic ids', () {
    expect(getTopicStatus('flood', items), 'Completed');
    expect(getTopicStatus('none', items), 'Not Started');
    expect(getCompletionPercentage('none', items), 0);
    expect(formatProgress('none', items), '0/0 (0%)');

    const List<ChecklistItem> numeric = <ChecklistItem>[
      ChecklistItem(id: 'x', topicId: '1', label: 'X', isDone: true),
    ];
    expect(getCompletedCount(1, numeric), 1);
    expect(getTopicStatus(1, numeric), 'Completed');
  });
}
