import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drillora_app/data/sample_topics.dart';
import 'package:drillora_app/models/checklist_item.dart';
import 'package:drillora_app/screens/topic_detail_screen.dart';
import 'package:drillora_app/state/app_state.dart';

void main() {
  testWidgets('shows topic details, toggles bookmark and opens checklist', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await tester.pumpWidget(
      MaterialApp(
        home: TopicDetailScreen(
          topic: sampleTopics.first,
          topicId: 0,
          state: state,
        ),
      ),
    );

    expect(find.text('Earthquake'), findsNWidgets(2));
    expect(find.text('During'), findsOneWidget);
    expect(find.text('Natural Hazard'), findsOneWidget);
    expect(find.text('Examples'), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    expect(
      find.text('Drop, Cover and Hold On under a sturdy table.'),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.star_border));
    await tester.pump();
    expect(state.isBookmarked(0), true);

    await tester.ensureVisible(find.text('Open Drill Checklist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Drill Checklist'));
    await tester.pumpAndSettle();

    expect(find.text('DURING'), findsOneWidget);
    expect(find.text('AFTER'), findsOneWidget);
    expect(
      find.text('Drop to the floor and cover your head and neck.'),
      findsOneWidget,
    );
  });

  testWidgets('disables checklist button when topic has no items', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TopicDetailScreen(
          topic: sampleTopics.first,
          topicId: 0,
          state: AppState(),
          checklist: const <ChecklistItem>[],
        ),
      ),
    );

    await tester.ensureVisible(find.text('Checklist coming soon'));
    await tester.pumpAndSettle();

    final Finder button = find.ancestor(
      of: find.text('Checklist coming soon'),
      matching: find.byWidgetPredicate(
        (Widget widget) => widget is ElevatedButton,
      ),
    );
    expect(button, findsOneWidget);
    expect(tester.widget<ElevatedButton>(button).onPressed, isNull);
    expect(find.text('Open Drill Checklist'), findsNothing);
  });

  testWidgets('opens quick reference from topic detail', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TopicDetailScreen(
          topic: sampleTopics.first,
          topicId: 0,
          state: AppState(),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Quick Reference'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quick Reference'));
    await tester.pumpAndSettle();

    expect(find.text('Quick Reference'), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    expect(
      find.text('Drop, Cover, Hold On is the default response.'),
      findsOneWidget,
    );
    expect(find.text('Examples'), findsNothing);
  });

  testWidgets('shows progress status and percentage', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await tester.pumpWidget(
      MaterialApp(
        home: TopicDetailScreen(
          topic: sampleTopics.first,
          topicId: 0,
          state: state,
        ),
      ),
    );

    expect(find.text('Not Started'), findsOneWidget);
    expect(find.text('0/5 (0%)'), findsOneWidget);

    state.setAllChecklistItems(0, <String>['earthquake-01'], isDone: true);
    await tester.pump();
    expect(find.text('In Progress'), findsOneWidget);
    expect(find.text('1/5 (20%)'), findsOneWidget);

    state.setAllChecklistItems(
      0,
      <String>[
        'earthquake-01',
        'earthquake-02',
        'earthquake-03',
        'earthquake-04',
        'earthquake-05',
      ],
      isDone: true,
    );
    await tester.pump();
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('5/5 (100%)'), findsOneWidget);
  });

  testWidgets('long title and category do not overflow detail layout', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final topic = sampleTopics.first.copyWith(
      title: 'ExtremelyLongTitleWithoutAnySpacesAtAll' * 8,
      category: 'ExtremelyLongCategoryLabelWithoutSpaces' * 4,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: TopicDetailScreen(
          topic: topic,
          topicId: 0,
          state: AppState(),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(topic.title), findsNWidgets(2));
  });

  testWidgets('reset state stays cleared after leaving and reopening checklist',
      (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final AppState state = AppState();
    await tester.pumpWidget(
      MaterialApp(
        home: TopicDetailScreen(
          topic: sampleTopics.first,
          topicId: 0,
          state: state,
        ),
      ),
    );

    await tester.ensureVisible(find.text('Open Drill Checklist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Drill Checklist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark all'));
    await tester.pumpAndSettle();
    expect(find.text('5/5 (100%)'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('0/5 (0%)'), findsOneWidget);
    expect(
      tester
          .widgetList<Checkbox>(find.byType(Checkbox))
          .every((Checkbox box) => box.value == false),
      true,
    );

    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(find.text('0/5 (0%)'), findsOneWidget);
    expect(find.text('Not Started'), findsOneWidget);

    await tester.ensureVisible(find.text('Open Drill Checklist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Drill Checklist'));
    await tester.pumpAndSettle();
    expect(find.text('0/5 (0%)'), findsOneWidget);
    expect(
      tester
          .widgetList<Checkbox>(find.byType(Checkbox))
          .every((Checkbox box) => box.value == false),
      true,
    );
  });
}
