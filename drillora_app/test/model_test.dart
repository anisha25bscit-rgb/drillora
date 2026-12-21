import 'package:flutter_test/flutter_test.dart';

import 'package:drillora_app/models/checklist_item.dart';
import 'package:drillora_app/models/drill_topic.dart';

void main() {
  test('models round-trip through JSON', () {
    final DrillTopic topic = DrillTopic(
      id: 't1',
      title: 'Evacuate',
      phase: 'Before',
      category: 'Fire',
      summary: 'Plan the exit',
      explanation: 'Know the route',
      examples: const <String>['Check exits'],
      checklistSteps: const <String>['Mark exits'],
      keyPoints: const <String>['Stay calm'],
    );

    final DrillTopic restored = DrillTopic.fromJson(topic.toJson());
    expect(restored.title, 'Evacuate');
    expect(restored.examples, <String>['Check exits']);

    final ChecklistItem item = ChecklistItem(
      id: 'c1',
      topicId: 't1',
      label: 'Mark exits',
    );

    final ChecklistItem restoredItem = ChecklistItem.fromJson(item.toJson());
    expect(restoredItem.isDone, false);
    expect(restoredItem.copyWith(isDone: true).isDone, true);
  });
}
