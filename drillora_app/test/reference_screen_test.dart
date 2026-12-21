import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drillora_app/data/sample_topics.dart';
import 'package:drillora_app/screens/reference_screen.dart';

void main() {
  testWidgets('shows compact reference with phase summary and key points', (
    WidgetTester tester,
  ) async {
    final topic = sampleTopics.first;
    await tester.pumpWidget(
      MaterialApp(home: ReferenceScreen(topic: topic)),
    );

    expect(find.text('Quick Reference'), findsOneWidget);
    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('During'), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    expect(find.text(topic.summary), findsOneWidget);
    expect(
      find.text('Drop, Cover, Hold On is the default response.'),
      findsOneWidget,
    );
    expect(find.text('Examples'), findsNothing);
    expect(find.text(topic.explanation), findsNothing);
  });
}
