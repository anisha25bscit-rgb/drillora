import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drillora_app/data/sample_topics.dart';
import 'package:drillora_app/screens/checklist_screen.dart';
import 'package:drillora_app/state/app_state.dart';

void main() {
  testWidgets('groups checklist items by phase and tracks progress', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await tester.pumpWidget(
      MaterialApp(
        home: ChecklistScreen(
          topic: sampleTopics.first,
          topicId: 0,
          state: state,
        ),
      ),
    );

    expect(find.text('DURING'), findsOneWidget);
    expect(find.text('AFTER'), findsOneWidget);
    expect(find.text('BEFORE'), findsNothing);
    expect(find.text('4 items'), findsOneWidget);
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('0/5 (0%)'), findsOneWidget);

    await tester.tap(
      find.text('Drop to the floor and cover your head and neck.'),
    );
    await tester.pump();
    expect(find.text('1/5 (20%)'), findsOneWidget);

    await tester.tap(find.text('Mark all'));
    await tester.pump();
    expect(find.text('5/5 (100%)'), findsOneWidget);
    expect(
      state.getTopicProgress(0).values.every((bool done) => done),
      true,
    );

    await tester.tap(find.text('Reset'));
    await tester.pump();
    expect(find.text('0/5 (0%)'), findsOneWidget);
    expect(
      state.getTopicProgress(0).values.any((bool done) => done),
      false,
    );
  });

  testWidgets('checkbox area is at least 44 by 44', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ChecklistScreen(
          topic: sampleTopics.first,
          topicId: 0,
          state: AppState(),
        ),
      ),
    );

    final Finder checkboxArea = find
        .byWidgetPredicate(
          (Widget widget) =>
              widget is SizedBox && widget.width == 44 && widget.height == 44,
        )
        .first;
    final Size size = tester.getSize(checkboxArea);

    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
  });
}
