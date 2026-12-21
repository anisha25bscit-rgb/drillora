import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drillora_app/data/sample_topics.dart';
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
}
