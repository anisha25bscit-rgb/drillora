import 'package:drillora_app/screens/topic_list_screen.dart';
import 'package:drillora_app/state/app_state.dart';
import 'package:drillora_app/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpTopicList(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: TopicListScreen(appState: AppState()),
      ),
    );
  }

  testWidgets('shows search field and category filter chips', (
    WidgetTester tester,
  ) async {
    await pumpTopicList(tester);

    expect(find.byType(TextField), findsOneWidget);
    expect(
      find.byKey(const ValueKey('category-filter-All')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('status-filter-All')), findsOneWidget);
    for (final filter in ['Bookmarked', 'In Progress', 'Completed']) {
      expect(find.widgetWithText(ChoiceChip, filter), findsOneWidget);
    }
    for (final category in [
      'Fire Safety',
      'First Aid',
      'Natural Disaster',
      'Preparedness',
    ]) {
      expect(find.widgetWithText(ChoiceChip, category), findsOneWidget);
    }
  });

  testWidgets('filters topics by title, summary, category, and phase', (
    WidgetTester tester,
  ) async {
    await pumpTopicList(tester);

    await tester.enterText(find.byType(TextField), 'earthquake');
    await tester.pump();
    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('Flood'), findsNothing);
    expect(find.text('Medical Emergency'), findsNothing);

    await tester.enterText(find.byType(TextField), 'smoke');
    await tester.pump();
    expect(find.text('Fire'), findsOneWidget);
    expect(find.text('Earthquake'), findsNothing);
    expect(find.text('Flood'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Preparedness');
    await tester.pump();
    expect(find.text('Evacuation Drill'), findsOneWidget);
    expect(find.text('Fire'), findsNothing);
    expect(find.text('Cyclone'), findsNothing);

    await tester.enterText(find.byType(TextField), 'During');
    await tester.pump();
    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('Fire'), findsOneWidget);
    expect(find.text('Medical Emergency'), findsOneWidget);
    expect(find.text('Flood'), findsNothing);
    expect(find.text('Cyclone'), findsNothing);
    expect(find.text('Evacuation Drill'), findsNothing);
  });

  testWidgets('filters topics by category chip', (
    WidgetTester tester,
  ) async {
    await pumpTopicList(tester);

    await tester.tap(
      find.widgetWithText(ChoiceChip, 'Natural Disaster'),
    );
    await tester.pump();

    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('Flood'), findsOneWidget);
    expect(find.text('Cyclone'), findsOneWidget);
    expect(find.text('Fire'), findsNothing);
    expect(find.text('Medical Emergency'), findsNothing);
    expect(find.text('Evacuation Drill'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('category-filter-All')));
    await tester.pump();
    expect(find.text('Fire'), findsOneWidget);
    expect(find.text('Medical Emergency'), findsOneWidget);
  });

  testWidgets('shows empty state when nothing matches and clears search', (
    WidgetTester tester,
  ) async {
    await pumpTopicList(tester);

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump();

    expect(find.text('No drills match your search'), findsOneWidget);
    expect(find.text('Earthquake'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();

    expect(find.text('No drills match your search'), findsNothing);
    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('Medical Emergency'), findsOneWidget);
  });

  testWidgets('shows empty state when search and category conflict', (
    WidgetTester tester,
  ) async {
    await pumpTopicList(tester);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Fire Safety'));
    await tester.pump();
    expect(find.text('Fire'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'earthquake');
    await tester.pump();

    expect(find.text('No drills match your search'), findsOneWidget);
    expect(find.text('Fire'), findsNothing);
  });
}
