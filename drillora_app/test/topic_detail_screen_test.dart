import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drillora_app/data/sample_topics.dart';
import 'package:drillora_app/screens/topic_detail_screen.dart';
import 'package:drillora_app/state/app_state.dart';

void main() {
  testWidgets('shows topic details and toggles bookmark', (
    WidgetTester tester,
  ) async {
    final AppState state = AppState();
    bool opened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: TopicDetailScreen(
          topic: sampleTopics.first,
          topicId: 0,
          state: state,
          onOpenChecklist: () => opened = true,
        ),
      ),
    );

    expect(find.text('Earthquake'), findsNWidgets(2));
    expect(find.text('During'), findsOneWidget);
    expect(find.text('Natural Hazard'), findsOneWidget);
    expect(find.text('Examples'), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    expect(
      find.text('Drop, Cover and Hold On under a sturdy table.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Open Drill Checklist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Drill Checklist'));
    expect(opened, true);

    await tester.tap(find.byIcon(Icons.star_border));
    await tester.pump();
    expect(state.isBookmarked(0), true);
  });
}
