import 'package:drillora_app/data/sample_checklists.dart';
import 'package:drillora_app/data/sample_topics.dart';
import 'package:drillora_app/screens/checklist_screen.dart';
import 'package:drillora_app/state/app_state.dart';
import 'package:drillora_app/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget buildScreen(AppState appState, {bool perTopic = false}) {
    return MaterialApp(
      theme: AppTheme.darkTheme,
      home: ChecklistScreen(
        appState: appState,
        topic: perTopic ? sampleTopics.first : null,
        topicKey: perTopic ? 1 : null,
      ),
    );
  }

  Future<void> useTallSurface(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 4200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('groups all checklist items by phase with progress summary', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final appState = AppState();
    await tester.pumpWidget(buildScreen(appState));

    expect(find.text('Drill Checklist'), findsOneWidget);
    expect(find.text('All Drills'), findsOneWidget);
    expect(find.text('Before'), findsOneWidget);
    expect(find.text('During'), findsOneWidget);
    expect(find.text('After'), findsOneWidget);
    expect(find.text('0/30 completed'), findsOneWidget);
    expect(find.text('Not Started'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(30));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    final beforeItems = sampleChecklists
        .where((item) => sampleTopics
            .firstWhere((topic) => topic.id == item.topicId)
            .phase == 'Before')
        .toList();
    final duringItems = sampleChecklists
        .where((item) => sampleTopics
            .firstWhere((topic) => topic.id == item.topicId)
            .phase == 'During')
        .toList();
    final afterItems = sampleChecklists
        .where((item) => sampleTopics
            .firstWhere((topic) => topic.id == item.topicId)
            .phase == 'After')
        .toList();

    expect(find.text('0/${beforeItems.length} done'), findsOneWidget);
    expect(find.text('0/${duringItems.length} done'), findsOneWidget);
    expect(find.text('0/${afterItems.length} done'), findsOneWidget);
    expect(find.text(beforeItems.first.label), findsOneWidget);
    expect(find.text(duringItems.first.label), findsOneWidget);
    expect(find.text(afterItems.first.label), findsOneWidget);
  });

  testWidgets('checkboxes have at least a 44x44 tap target and toggle items', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    await tester.pumpWidget(buildScreen(appState));

    final checkboxSize = tester.getSize(find.byType(Checkbox).first);
    expect(checkboxSize.width, greaterThanOrEqualTo(44));
    expect(checkboxSize.height, greaterThanOrEqualTo(44));

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();

    expect(appState.checklistProgress[4]?['cyclone-1'], isTrue);
    expect(find.text('1/30 completed'), findsOneWidget);
    expect(find.text('In Progress'), findsOneWidget);
    expect(find.text('1/10 done'), findsOneWidget);

    await tester.tap(find.text('Track official cyclone warnings and alerts daily.'));
    await tester.pump();

    expect(appState.checklistProgress[4]?['cyclone-1'], isFalse);
    expect(find.text('0/30 completed'), findsOneWidget);
  });

  testWidgets('rapid double tap on a checkbox keeps it completed', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final appState = AppState();
    await tester.pumpWidget(buildScreen(appState, perTopic: true));

    final checkbox = find.byType(Checkbox).first;
    await tester.tap(checkbox);
    await tester.tap(checkbox);
    await tester.pump();

    expect(appState.checklistProgress[1]?['earthquake-1'], isTrue);
    expect(find.text('1/5 completed'), findsOneWidget);
    expect(find.text('In Progress'), findsOneWidget);
  });

  testWidgets('Mark all completes every item and Reset clears them', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final appState = AppState();
    var notifications = 0;
    appState.addListener(() => notifications++);
    await tester.pumpWidget(buildScreen(appState));

    final resetFinder = find.widgetWithText(OutlinedButton, 'Reset');
    final markAllFinder = find.widgetWithText(OutlinedButton, 'Mark all');
    expect(tester.widget<OutlinedButton>(resetFinder).onPressed, isNull);
    expect(tester.widget<OutlinedButton>(markAllFinder).onPressed, isNotNull);

    await tester.tap(markAllFinder);
    await tester.pump();

    expect(notifications, 1);
    expect(find.text('30/30 completed'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(tester.widget<OutlinedButton>(markAllFinder).onPressed, isNull);
    expect(tester.widget<OutlinedButton>(resetFinder).onPressed, isNotNull);
    for (final topic in sampleTopics) {
      final key = sampleTopics.indexOf(topic) + 1;
      final items = sampleChecklists
          .where((item) => item.topicId == topic.id)
          .toList();
      for (final item in items) {
        expect(appState.checklistProgress[key]?[item.id], isTrue);
      }
    }

    await tester.tap(resetFinder);
    await tester.pump();

    expect(notifications, 2);
    expect(find.text('0/30 completed'), findsOneWidget);
    expect(find.text('Not Started'), findsOneWidget);
    expect(tester.widget<OutlinedButton>(markAllFinder).onPressed, isNotNull);
    expect(tester.widget<OutlinedButton>(resetFinder).onPressed, isNull);
    for (final topic in sampleTopics) {
      final key = sampleTopics.indexOf(topic) + 1;
      final items = sampleChecklists
          .where((item) => item.topicId == topic.id)
          .toList();
      for (final item in items) {
        expect(appState.checklistProgress[key]?[item.id] ?? false, isFalse);
      }
    }
  });

  testWidgets('completion changes animate tiles, status, and progress bar', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final appState = AppState();
    await tester.pumpWidget(buildScreen(appState, perTopic: true));

    expect(find.byType(AnimatedContainer), findsWidgets);
    expect(find.byType(AnimatedDefaultTextStyle), findsWidgets);
    expect(find.byType(TweenAnimationBuilder<double>), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    final progress = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(progress.value, closeTo(0.2, 0.001));
    expect(find.text('1/5 completed'), findsOneWidget);
    expect(find.text('In Progress'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Mark all'));
    await tester.pumpAndSettle();

    final fullProgress = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(fullProgress.value, closeTo(1.0, 0.001));
    expect(find.text('5/5 completed'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
  });

  testWidgets('per-topic mode shows only that topic phase and marks all five', (
    WidgetTester tester,
  ) async {
    await useTallSurface(tester);
    final appState = AppState();
    await tester.pumpWidget(buildScreen(appState, perTopic: true));

    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('0/5 completed'), findsOneWidget);
    expect(find.text('During'), findsOneWidget);
    expect(find.text('Before'), findsNothing);
    expect(find.text('After'), findsNothing);
    expect(find.byType(Checkbox), findsNWidgets(5));

    await tester.tap(find.widgetWithText(OutlinedButton, 'Mark all'));
    await tester.pump();

    expect(find.text('5/5 completed'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(appState.checklistProgress[1]?.length, 5);
    expect(find.text('5/5 done'), findsOneWidget);
  });
}
