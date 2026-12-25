import 'package:drillora_app/data/sample_topics.dart';
import 'package:drillora_app/screens/reference_screen.dart';
import 'package:drillora_app/screens/topic_detail_screen.dart';
import 'package:drillora_app/state/app_state.dart';
import 'package:drillora_app/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final topic = sampleTopics.first;

  testWidgets('shows only phase summary and key points in a compact layout', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: ReferenceScreen(topic: topic),
      ),
    );

    expect(find.text('Quick Reference'), findsOneWidget);
    expect(find.text('Phase Summary'), findsOneWidget);
    expect(find.text(topic.phase), findsOneWidget);
    expect(find.text(topic.summary), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    expect(find.text('${topic.keyPoints.length} essentials'), findsOneWidget);
    for (final point in topic.keyPoints) {
      expect(find.text(point), findsOneWidget);
    }

    expect(find.text('Explanation'), findsNothing);
    expect(find.text('Examples'), findsNothing);
    expect(find.text(topic.explanation), findsNothing);
    expect(find.text('Open Drill Checklist'), findsNothing);
    expect(find.byType(Scrollable), findsOneWidget);
  });

  testWidgets('Quick Reference button opens the reference screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: TopicDetailScreen(topic: topic, appState: AppState()),
      ),
    );

    await tester.tap(find.text('Quick Reference'));
    await tester.pumpAndSettle();

    expect(find.byType(ReferenceScreen), findsOneWidget);
    expect(find.text('Phase Summary'), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    for (final point in topic.keyPoints) {
      expect(find.text(point), findsOneWidget);
    }
    expect(
      find.text(
        'Drop to your hands and knees before the shaking knocks you down.',
      ),
      findsNothing,
    );
  });

  testWidgets('onOpenReference callback overrides default navigation', (
    WidgetTester tester,
  ) async {
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: TopicDetailScreen(
          topic: topic,
          appState: AppState(),
          onOpenReference: () => opened = true,
        ),
      ),
    );

    await tester.tap(find.text('Quick Reference'));
    await tester.pump();

    expect(opened, isTrue);
    expect(find.byType(ReferenceScreen), findsNothing);
  });
}
