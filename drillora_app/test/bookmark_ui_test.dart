import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drillora_app/data/sample_topics.dart';
import 'package:drillora_app/models/drill_topic.dart';
import 'package:drillora_app/screens/topic_detail_screen.dart';
import 'package:drillora_app/screens/topic_list_screen.dart';
import 'package:drillora_app/state/app_state.dart';

void main() {
  testWidgets('list and detail bookmark stars stay in sync via AppState', (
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

    expect(find.byIcon(Icons.star), findsNothing);
    await tester.tap(find.byIcon(Icons.star_border).first);
    await tester.pump();
    expect(state.isBookmarked(0), true);
    expect(find.byIcon(Icons.star), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: TopicDetailScreen(
          topic: sampleTopics.first,
          topicId: 0,
          state: state,
        ),
      ),
    );

    expect(find.byIcon(Icons.star), findsOneWidget);
    await tester.tap(find.byIcon(Icons.star));
    await tester.pump();
    expect(state.isBookmarked(0), false);
    expect(find.byIcon(Icons.star_border), findsOneWidget);
  });

  testWidgets('bookmark toggled on detail updates topic list after back', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final AppState state = AppState();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) => TopicListScreen(
            state: state,
            topics: sampleTopics.sublist(0, 1),
            onTopicTap: (DrillTopic topic) {
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) => TopicDetailScreen(
                    topic: topic,
                    topicId: 0,
                    state: state,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Earthquake'));
    await tester.pumpAndSettle();
    expect(find.text('Examples'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star_border));
    await tester.pump();
    expect(state.isBookmarked(0), true);

    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(find.text('Drill Topics'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey<String>('summary-bookmarked')),
          )
          .data,
      '1',
    );
  });
}
