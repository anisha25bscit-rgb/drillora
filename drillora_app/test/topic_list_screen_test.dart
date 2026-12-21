import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drillora_app/data/sample_topics.dart';
import 'package:drillora_app/models/drill_topic.dart';
import 'package:drillora_app/screens/topic_list_screen.dart';
import 'package:drillora_app/state/app_state.dart';
import 'package:drillora_app/widgets/progress_badge.dart';

void main() {
  testWidgets('shows topic cards with phase, category and progress', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(home: TopicListScreen(state: AppState())),
    );

    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('During'), findsWidgets);
    expect(find.text('Natural Hazard'), findsWidgets);
    expect(find.text('0/5 (0%)'), findsWidgets);
    expect(find.byIcon(Icons.star_border), findsWidgets);
  });

  testWidgets('bookmark star toggles state', (WidgetTester tester) async {
    final AppState state = AppState();
    await tester.pumpWidget(
      MaterialApp(
        home: TopicListScreen(
          state: state,
          topics: sampleTopics.sublist(0, 1),
        ),
      ),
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
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(home: TopicListScreen(state: AppState())),
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('category-filter-Fire Safety')),
    );
    await tester.pump();
    expect(find.text('Fire'), findsOneWidget);
    expect(find.text('Earthquake'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey<String>('category-filter-All')),
    );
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

  testWidgets('shows friendly empty state for bookmarked filter', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(home: TopicListScreen(state: AppState())),
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('status-filter-Bookmarked')),
    );
    await tester.pump();
    expect(
      find.text('No bookmarked drills yet — tap the star to save one'),
      findsOneWidget,
    );
  });

  testWidgets('shows empty state when there are no drills', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TopicListScreen(
          state: AppState(),
          topics: const <DrillTopic>[],
        ),
      ),
    );

    expect(find.text('No drills here yet'), findsOneWidget);
  });

  testWidgets('shows empty state when status filter has no matches', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(home: TopicListScreen(state: AppState())),
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('status-filter-In Progress')),
    );
    await tester.pump();
    expect(find.text('No drills here yet'), findsOneWidget);
  });

  testWidgets('supports pull-to-refresh', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(home: TopicListScreen(state: AppState())),
    );

    expect(find.byType(RefreshIndicator), findsOneWidget);
    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Earthquake'), findsOneWidget);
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

    expect(find.text('Not Started'), findsNWidgets(2));
    expect(find.text('0/5 (0%)'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('section-header-Not Started')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('section-header-In Progress')),
      findsNothing,
    );
    expect(
      tester.widget<ProgressBadge>(find.byType(ProgressBadge)).status,
      'Not Started',
    );

    state.setAllChecklistItems(0, <String>['earthquake-01'], isDone: true);
    await tester.pump();
    expect(
      find.byKey(const ValueKey<String>('section-header-In Progress')),
      findsOneWidget,
    );
    expect(
      tester.widget<ProgressBadge>(find.byType(ProgressBadge)).status,
      'In Progress',
    );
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
    expect(
      find.byKey(const ValueKey<String>('section-header-Completed')),
      findsOneWidget,
    );
    expect(
      tester.widget<ProgressBadge>(find.byType(ProgressBadge)).status,
      'Completed',
    );
    expect(find.text('5/5 (100%)'), findsOneWidget);
  });

  testWidgets('groups topics into sorted sections with counts', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final AppState state = AppState();
    state.setAllChecklistItems(0, <String>['earthquake-01'], isDone: true);
    state.setAllChecklistItems(
      1,
      <String>['fire-01', 'fire-02', 'fire-03', 'fire-04', 'fire-05'],
      isDone: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TopicListScreen(
          state: state,
          topics: <DrillTopic>[
            sampleTopics[0],
            sampleTopics[1],
            sampleTopics[2],
            sampleTopics[3],
          ],
        ),
      ),
    );

    final Finder inProgressHeader = find.byKey(
      const ValueKey<String>('section-header-In Progress'),
    );
    final Finder notStartedHeader = find.byKey(
      const ValueKey<String>('section-header-Not Started'),
    );
    final Finder completedHeader = find.byKey(
      const ValueKey<String>('section-header-Completed'),
    );

    expect(inProgressHeader, findsOneWidget);
    expect(notStartedHeader, findsOneWidget);
    expect(completedHeader, findsOneWidget);
    expect(
      find.descendant(of: inProgressHeader, matching: find.text('1')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: notStartedHeader, matching: find.text('2')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: completedHeader, matching: find.text('1')),
      findsOneWidget,
    );

    expect(
      tester.getTopLeft(inProgressHeader).dy,
      lessThan(tester.getTopLeft(notStartedHeader).dy),
    );
    expect(
      tester.getTopLeft(notStartedHeader).dy,
      lessThan(tester.getTopLeft(completedHeader).dy),
    );
    expect(
      tester.getTopLeft(find.text('Cyclone')).dy,
      lessThan(tester.getTopLeft(find.text('Flood')).dy),
    );
  });

  testWidgets('shows summary counts and filters by bookmark and status', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final AppState state = AppState();
    state.setAllChecklistItems(0, <String>['earthquake-01'], isDone: true);
    state.setAllChecklistItems(
      1,
      <String>['fire-01', 'fire-02', 'fire-03', 'fire-04', 'fire-05'],
      isDone: true,
    );
    state.toggleBookmark(0);
    state.toggleBookmark(1);

    await tester.pumpWidget(
      MaterialApp(home: TopicListScreen(state: state)),
    );

    String summary(String key) =>
        tester.widget<Text>(find.byKey(ValueKey<String>('summary-$key'))).data!;

    expect(summary('total'), '6');
    expect(summary('bookmarked'), '2');
    expect(summary('in-progress'), '1');
    expect(summary('completed'), '1');
    expect(find.text('1 of 6 drills completed'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('status-filter-Bookmarked')),
    );
    await tester.pump();
    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('Fire'), findsOneWidget);
    expect(find.text('Cyclone'), findsNothing);
    expect(find.text('Flood'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey<String>('status-filter-In Progress')),
    );
    await tester.pump();
    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('Fire'), findsNothing);
    expect(find.text('Cyclone'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey<String>('status-filter-Completed')),
    );
    await tester.pump();
    expect(find.text('Fire'), findsOneWidget);
    expect(find.text('Earthquake'), findsNothing);
    expect(find.text('Cyclone'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey<String>('status-filter-All')),
    );
    await tester.pump();
    expect(find.text('Cyclone'), findsOneWidget);
    expect(find.text('Earthquake'), findsOneWidget);
  });

  testWidgets('long titles do not overflow topic cards', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final DrillTopic topic = sampleTopics.first.copyWith(
      title: 'ExtremelyLongTitleWithoutAnySpacesAtAll' * 8,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: TopicListScreen(
          state: AppState(),
          topics: <DrillTopic>[topic],
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(topic.title), findsOneWidget);
  });
}
