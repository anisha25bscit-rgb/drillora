import 'package:drillora_app/data/sample_topics.dart';
import 'package:drillora_app/models/drill_topic.dart';
import 'package:drillora_app/screens/topic_detail_screen.dart';
import 'package:drillora_app/state/app_state.dart';
import 'package:drillora_app/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final topic = sampleTopics.first;

  Widget buildScreen(
    AppState appState, {
    VoidCallback? onOpenChecklist,
    DrillTopic? customTopic,
  }) {
    return MaterialApp(
      theme: AppTheme.darkTheme,
      home: TopicDetailScreen(
        topic: customTopic ?? topic,
        appState: appState,
        onOpenChecklist: onOpenChecklist,
      ),
    );
  }

  testWidgets('renders all topic detail sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildScreen(AppState()));

    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('During'), findsOneWidget);
    expect(find.text('Natural Disaster'), findsOneWidget);
    expect(find.text(topic.summary), findsOneWidget);
    expect(find.text('Explanation'), findsOneWidget);
    expect(find.text(topic.explanation), findsOneWidget);
    expect(find.text('Examples'), findsOneWidget);
    for (final example in topic.examples) {
      expect(find.text(example), findsOneWidget);
    }
    expect(find.text('Key Points'), findsOneWidget);
    for (final point in topic.keyPoints) {
      expect(find.text(point), findsOneWidget);
    }
    expect(find.text('Open Drill Checklist'), findsOneWidget);
  });

  testWidgets('bookmark toggle in the AppBar updates state', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    await tester.pumpWidget(buildScreen(appState));

    expect(appState.isBookmarked(1), isFalse);
    expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star_border_rounded));
    await tester.pump();

    expect(appState.isBookmarked(1), isTrue);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star_rounded));
    await tester.pump();

    expect(appState.isBookmarked(1), isFalse);
    expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);
  });

  testWidgets('Open Drill Checklist invokes the callback', (
    WidgetTester tester,
  ) async {
    var opened = false;
    await tester.pumpWidget(
      buildScreen(AppState(), onOpenChecklist: () => opened = true),
    );

    await tester.tap(find.text('Open Drill Checklist'));
    await tester.pump();

    expect(opened, isTrue);
  });

  testWidgets('Open Drill Checklist navigates to the checklist screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildScreen(AppState()));

    await tester.tap(find.text('Open Drill Checklist'));
    await tester.pumpAndSettle();

    expect(find.text('Drill Checklist'), findsOneWidget);
    expect(
      find.text(
        'Drop to your hands and knees before the shaking knocks you down.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('progress badge follows checklist status with colors', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    await tester.pumpWidget(buildScreen(appState));

    Color? statusColor(String label) {
      return tester.widget<Text>(find.text(label)).style?.color;
    }

    expect(find.text('Not Started'), findsOneWidget);
    expect(statusColor('Not Started'), AppColors.textSecondary);
    expect(find.text('0/5 completed'), findsOneWidget);

    appState.toggleChecklistItem(1, 'earthquake-1');
    await tester.pump();

    expect(find.text('In Progress'), findsOneWidget);
    expect(statusColor('In Progress'), AppColors.warning);
    expect(find.text('1/5 completed'), findsOneWidget);

    for (var index = 2; index <= 5; index++) {
      appState.toggleChecklistItem(1, 'earthquake-$index');
    }
    await tester.pump();

    expect(find.text('Completed'), findsOneWidget);
    expect(statusColor('Completed'), AppColors.safe);
    expect(find.text('5/5 completed'), findsOneWidget);
  });

  testWidgets('shows disabled Checklist coming soon when no checklist exists', (
    WidgetTester tester,
  ) async {
    const noChecklistTopic = DrillTopic(
      id: 'wildfire',
      title: 'Wildfire',
      phase: 'Before',
      category: 'Natural Disaster',
      summary: 'Prepare your home before a wildfire approaches.',
      explanation: 'Wildfire drills cover evacuation zones and defensible space.',
      examples: ['Grass fire spreading toward homes'],
      checklistSteps: [],
      keyPoints: ['Know your evacuation zone.'],
    );

    await tester.pumpWidget(
      buildScreen(AppState(), customTopic: noChecklistTopic),
    );

    expect(find.text('Open Drill Checklist'), findsNothing);
    expect(find.text('Checklist coming soon'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Checklist coming soon'),
    );
    expect(button.onPressed, isNull);

    await tester.tap(find.text('Checklist coming soon'));
    await tester.pumpAndSettle();

    expect(find.text('Drill Checklist'), findsNothing);
  });
}
