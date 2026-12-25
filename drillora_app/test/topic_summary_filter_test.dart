import 'package:drillora_app/data/sample_topics.dart';
import 'package:drillora_app/models/drill_topic.dart';
import 'package:drillora_app/screens/topic_list_screen.dart';
import 'package:drillora_app/state/app_state.dart';
import 'package:drillora_app/theme/app_theme.dart';
import 'package:drillora_app/utils/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpTopicList(
    WidgetTester tester,
    AppState appState, {
    List<DrillTopic> topics = sampleTopics,
  }) async {
    tester.view.physicalSize = const Size(1000, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: TopicListScreen(appState: appState, topics: topics),
      ),
    );
  }

  String summaryValue(WidgetTester tester, String id) {
    final finder = find.byKey(ValueKey('summary-$id-value'));
    expect(finder, findsOneWidget);
    return tester.widget<Text>(finder).data ?? '';
  }

  testWidgets('shows summary counts, completion text, and filter chips', (
    WidgetTester tester,
  ) async {
    await pumpTopicList(tester, AppState());

    expect(summaryValue(tester, 'total'), '6');
    expect(summaryValue(tester, 'bookmarked'), '0');
    expect(summaryValue(tester, 'inProgress'), '0');
    expect(summaryValue(tester, 'completed'), '0');
    expect(find.text('0 of 6 drills completed'), findsOneWidget);

    for (final id in ['total', 'bookmarked', 'inProgress', 'completed']) {
      expect(find.byKey(ValueKey('summary-$id-label')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('status-filter-All')), findsOneWidget);
    expect(
      find.widgetWithText(ChoiceChip, 'Bookmarked'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(ChoiceChip, 'In Progress'),
      findsOneWidget,
    );
    expect(find.widgetWithText(ChoiceChip, 'Completed'), findsOneWidget);
  });

  testWidgets('summary counts update when bookmarks and progress change', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    await pumpTopicList(tester, appState);

    appState.toggleBookmark(1);
    appState.toggleChecklistItem(1, 'earthquake-1');
    for (var index = 1; index <= 5; index++) {
      appState.toggleChecklistItem(2, 'fire-$index');
    }
    await tester.pump();

    expect(summaryValue(tester, 'total'), '6');
    expect(summaryValue(tester, 'bookmarked'), '1');
    expect(summaryValue(tester, 'inProgress'), '1');
    expect(summaryValue(tester, 'completed'), '1');
    expect(find.text('1 of 6 drills completed'), findsOneWidget);
  });

  testWidgets('status filter chips filter sections and topics', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    appState.toggleBookmark(4);
    appState.toggleChecklistItem(1, 'earthquake-1');
    for (var index = 1; index <= 5; index++) {
      appState.toggleChecklistItem(2, 'fire-$index');
    }
    await pumpTopicList(tester, appState);

    expect(
      find.text(sampleTopics.firstWhere((topic) => topic.id == 'cyclone').title),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('status-filter-Bookmarked')));
    await tester.pump();

    expect(find.text('Cyclone'), findsOneWidget);
    expect(find.text('Not Started (1)'), findsOneWidget);
    expect(find.text('Earthquake'), findsNothing);
    expect(find.text('Fire'), findsNothing);
    expect(summaryValue(tester, 'total'), '6');

    await tester.tap(find.byKey(const ValueKey('status-filter-In Progress')));
    await tester.pump();

    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('In Progress (1)'), findsOneWidget);
    expect(find.text('Cyclone'), findsNothing);
    expect(find.text('Fire'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('status-filter-Completed')));
    await tester.pump();

    expect(find.text('Fire'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);
    expect(find.text('Cyclone'), findsNothing);
    expect(find.text('Earthquake'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('status-filter-All')));
    await tester.pump();

    for (final topic in sampleTopics) {
      expect(find.text(topic.title), findsOneWidget);
    }
    expect(find.text('In Progress (1)'), findsOneWidget);
    expect(find.text('Not Started (4)'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);
  });

  testWidgets('empty status filter shows the friendly empty state', (
    WidgetTester tester,
  ) async {
    await pumpTopicList(tester, AppState());

    await tester.tap(find.byKey(const ValueKey('status-filter-Completed')));
    await tester.pump();

    expect(find.text('No drills here yet'), findsOneWidget);
    expect(find.text('No drills match your search'), findsNothing);
    expect(find.text('Earthquake'), findsNothing);
    expect(summaryValue(tester, 'total'), '6');
  });

  testWidgets('bookmarked filter explains how to save a drill when empty', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    await pumpTopicList(tester, appState);

    await tester.tap(find.byKey(const ValueKey('status-filter-Bookmarked')));
    await tester.pump();

    expect(
      find.text('No bookmarked drills yet — tap the star to save one'),
      findsOneWidget,
    );
    expect(find.text('No drills here yet'), findsNothing);

    appState.toggleBookmark(4);
    await tester.pump();

    expect(
      find.text('No bookmarked drills yet — tap the star to save one'),
      findsNothing,
    );
    expect(find.text('Cyclone'), findsOneWidget);
  });

  testWidgets('shows friendly empty state when no drills are available', (
    WidgetTester tester,
  ) async {
    await pumpTopicList(tester, AppState(), topics: const []);

    expect(find.text('No drills here yet'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);
  });

  testWidgets('pull to refresh reloads persisted state', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      AppStorage.bookmarksKey: '[4]',
    });
    final appState = AppState();
    await pumpTopicList(tester, appState);
    expect(summaryValue(tester, 'bookmarked'), '0');

    final refreshFinder = find.byType(RefreshIndicator);
    expect(refreshFinder, findsOneWidget);
    expect(
      tester.widget<RefreshIndicator>(refreshFinder).onRefresh,
      isNotNull,
    );

    await tester.drag(find.byType(ListView), const Offset(0, 900));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(appState.isBookmarked(4), isTrue);
    expect(summaryValue(tester, 'bookmarked'), '1');
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
  });

  testWidgets('status filter combines with search and category filters', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    appState.toggleBookmark(4);
    appState.toggleBookmark(1);
    await pumpTopicList(tester, appState);

    await tester.tap(find.byKey(const ValueKey('status-filter-Bookmarked')));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'During');
    await tester.pump();

    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('Cyclone'), findsNothing);
    expect(find.text('Not Started (1)'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('category-filter-Natural Disaster')),
    );
    await tester.pump();
    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('Not Started (1)'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('category-filter-First Aid')));
    await tester.pump();
    expect(find.text('No drills match your search'), findsOneWidget);
  });
}
