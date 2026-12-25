import 'package:drillora_app/screens/topic_list_screen.dart';
import 'package:drillora_app/state/app_state.dart';
import 'package:drillora_app/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpTopicList(WidgetTester tester, AppState appState) async {
    tester.view.physicalSize = const Size(1000, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: TopicListScreen(appState: appState),
      ),
    );
  }

  double topOf(WidgetTester tester, String text) {
    return tester.getTopLeft(find.text(text)).dy;
  }

  testWidgets('groups all topics under Not Started sorted alphabetically', (
    WidgetTester tester,
  ) async {
    await pumpTopicList(tester, AppState());

    expect(find.text('Not Started (6)'), findsOneWidget);
    expect(find.textContaining('In Progress ('), findsNothing);
    expect(find.textContaining('Completed ('), findsNothing);

    const sortedTitles = [
      'Cyclone',
      'Earthquake',
      'Evacuation Drill',
      'Fire',
      'Flood',
      'Medical Emergency',
    ];
    for (var index = 0; index < sortedTitles.length - 1; index++) {
      expect(
        topOf(tester, sortedTitles[index]),
        lessThan(topOf(tester, sortedTitles[index + 1])),
      );
    }
  });

  testWidgets('shows status sections in order with counts and alphabetical items', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    appState.toggleChecklistItem(4, 'cyclone-1');
    appState.toggleChecklistItem(3, 'flood-1');
    for (var index = 1; index <= 5; index++) {
      appState.toggleChecklistItem(2, 'fire-$index');
    }

    await pumpTopicList(tester, appState);

    expect(find.text('In Progress (2)'), findsOneWidget);
    expect(find.text('Not Started (3)'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);

    expect(topOf(tester, 'In Progress (2)'), lessThan(topOf(tester, 'Not Started (3)')));
    expect(topOf(tester, 'Not Started (3)'), lessThan(topOf(tester, 'Completed (1)')));

    expect(topOf(tester, 'Cyclone'), lessThan(topOf(tester, 'Flood')));
    expect(topOf(tester, 'Flood'), lessThan(topOf(tester, 'Earthquake')));
    expect(topOf(tester, 'Earthquake'), lessThan(topOf(tester, 'Evacuation Drill')));
    expect(
      topOf(tester, 'Evacuation Drill'),
      lessThan(topOf(tester, 'Medical Emergency')),
    );
    expect(topOf(tester, 'Medical Emergency'), lessThan(topOf(tester, 'Fire')));
  });

  testWidgets('filtered results keep accurate section counts', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    appState.toggleChecklistItem(1, 'earthquake-1');
    await pumpTopicList(tester, appState);

    expect(find.text('In Progress (1)'), findsOneWidget);
    expect(find.text('Not Started (5)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'During');
    await tester.pump();

    expect(find.text('In Progress (1)'), findsOneWidget);
    expect(find.text('Not Started (2)'), findsOneWidget);
    expect(find.text('Completed (0)'), findsNothing);
    expect(find.textContaining('Not Started (5)'), findsNothing);
  });
}
