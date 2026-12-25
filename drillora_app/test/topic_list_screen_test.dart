import 'package:drillora_app/screens/topic_list_screen.dart';
import 'package:drillora_app/state/app_state.dart';
import 'package:drillora_app/theme/app_theme.dart';
import 'package:drillora_app/widgets/status_badge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  void useTallSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(1000, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget buildScreen(AppState appState, {ValueChanged<String>? onTopicTap}) {
    return MaterialApp(
      theme: AppTheme.darkTheme,
      home: TopicListScreen(
        appState: appState,
        onTopicTap: onTopicTap == null ? null : (topic) => onTopicTap(topic.id),
      ),
    );
  }

  testWidgets('renders topic cards with phase, category, summary and status', (
    WidgetTester tester,
  ) async {
    useTallSurface(tester);

    final appState = AppState();
    await tester.pumpWidget(buildScreen(appState));

    expect(find.text('Explore Drills'), findsOneWidget);
    for (final title in [
      'Earthquake',
      'Fire',
      'Flood',
      'Cyclone',
      'Medical Emergency',
      'Evacuation Drill',
    ]) {
      expect(find.text(title), findsOneWidget);
    }
    expect(find.text('Before'), findsNWidgets(2));
    expect(find.text('During'), findsNWidgets(3));
    expect(find.text('After'), findsOneWidget);
    expect(find.text('Natural Disaster'), findsNWidgets(4));
    expect(find.text('Fire Safety'), findsNWidgets(2));
    expect(find.text('First Aid'), findsNWidgets(2));
    expect(find.text('Preparedness'), findsNWidgets(2));
    expect(
      find.text(
        'Protect yourself from falling debris while the ground shakes, then evacuate carefully once it stops.',
      ),
      findsOneWidget,
    );
    expect(find.text('Not Started'), findsNWidgets(6));
    expect(find.text('0/5 completed'), findsNWidgets(6));
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(6));
  });

  testWidgets('toggles the bookmark star from the card', (
    WidgetTester tester,
  ) async {
    useTallSurface(tester);
    final appState = AppState();
    await tester.pumpWidget(buildScreen(appState));

    expect(appState.isBookmarked(4), isFalse);
    await tester.tap(find.byIcon(Icons.star_border_rounded).first);
    await tester.pump();

    expect(appState.isBookmarked(4), isTrue);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star_rounded));
    await tester.pump();

    expect(appState.isBookmarked(4), isFalse);
  });

  testWidgets('progress badge updates when checklist items are done', (
    WidgetTester tester,
  ) async {
    useTallSurface(tester);
    final appState = AppState();
    await tester.pumpWidget(buildScreen(appState));

    Color? badgeStatusColor(String label) {
      final finder = find.descendant(
        of: find.byType(StatusBadge),
        matching: find.text(label),
      );
      expect(finder, findsOneWidget);
      return tester.widget<Text>(finder).style?.color;
    }

    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byType(StatusBadge),
              matching: find.text('Not Started'),
            ).first,
          )
          .style
          ?.color,
      AppColors.textSecondary,
    );
    appState.toggleChecklistItem(1, 'earthquake-1');
    await tester.pump();

    expect(badgeStatusColor('In Progress'), AppColors.warning);
    expect(find.text('1/5 completed'), findsOneWidget);

    for (final itemId in [
      'earthquake-2',
      'earthquake-3',
      'earthquake-4',
      'earthquake-5',
    ]) {
      appState.toggleChecklistItem(1, itemId);
    }
    await tester.pump();

    expect(badgeStatusColor('Completed'), AppColors.safe);
    expect(find.text('5/5 completed'), findsOneWidget);
  });

  testWidgets('calls onTopicTap when a card is tapped', (
    WidgetTester tester,
  ) async {
    useTallSurface(tester);
    String? tappedTopicId;
    await tester.pumpWidget(
      buildScreen(AppState(), onTopicTap: (id) => tappedTopicId = id),
    );

    await tester.tap(find.text('Fire'));
    await tester.pump();

    expect(tappedTopicId, 'fire');
  });
}
