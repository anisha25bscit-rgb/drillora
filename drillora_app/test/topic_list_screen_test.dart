import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drillora_app/data/sample_topics.dart';
import 'package:drillora_app/screens/topic_list_screen.dart';
import 'package:drillora_app/state/app_state.dart';

void main() {
  testWidgets('shows topic cards with phase, category and progress', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: TopicListScreen(state: AppState())),
    );

    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('During'), findsOneWidget);
    expect(find.text('Natural Hazard'), findsWidgets);
    expect(find.text('0/5 (0%)'), findsWidgets);
    expect(find.byIcon(Icons.star_border), findsWidgets);
  });

  testWidgets('bookmark star toggles state', (WidgetTester tester) async {
    final AppState state = AppState();
    await tester.pumpWidget(
      MaterialApp(home: TopicListScreen(state: state)),
    );

    expect(state.isBookmarked(0), false);
    await tester.tap(find.byIcon(Icons.star_border).first);
    await tester.pump();
    expect(state.isBookmarked(0), true);
  });

  testWidgets('searches by title, summary and phase', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: TopicListScreen(state: AppState())),
    );

    await tester.enterText(find.byType(TextField), 'flood');
    await tester.pump();
    expect(find.text('Flood'), findsOneWidget);
    expect(find.text('Earthquake'), findsNothing);

    await tester.enterText(find.byType(TextField), 'After');
    await tester.pump();
    expect(find.text('Flood'), findsOneWidget);
    expect(find.text('Fire'), findsNothing);
  });

  testWidgets('filters by category chip', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: TopicListScreen(state: AppState())),
    );

    await tester.tap(find.widgetWithText(FilterChip, 'Fire Safety'));
    await tester.pump();
    expect(find.text('Fire'), findsOneWidget);
    expect(find.text('Earthquake'), findsNothing);

    await tester.tap(find.widgetWithText(FilterChip, 'All'));
    await tester.pump();
    expect(find.text('Earthquake'), findsOneWidget);
  });

  testWidgets('shows empty message when nothing matches', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: TopicListScreen(state: AppState())),
    );

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump();
    expect(find.text('No drills match your search'), findsOneWidget);
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('shows not started, in progress and completed badges', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    await tester.pumpWidget(
      MaterialApp(
        home: TopicListScreen(
          state: state,
          topics: sampleTopics.sublist(0, 1),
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
}
