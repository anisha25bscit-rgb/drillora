import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drillora_app/screens/topic_list_screen.dart';
import 'package:drillora_app/state/app_state.dart';

void main() {
  testWidgets('shows topic cards with phase, category and progress', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: TopicListScreen(state: AppState())),
    );

    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.text('During'), findsOneWidget);
    expect(find.text('Natural Hazard'), findsWidgets);
    expect(find.text('0/5 (0%)'), findsWidgets);
    expect(find.byIcon(Icons.star_border), findsWidgets);
  });

  testWidgets('bookmark star toggles state', (WidgetTester tester) async {
    final AppState state = AppState();
    await tester.pumpWidget(
      MaterialApp(home: TopicListScreen(state: state)),
    );

    expect(state.isBookmarked(0), false);
    await tester.tap(find.byIcon(Icons.star_border).first);
    await tester.pump();
    expect(state.isBookmarked(0), true);
  });
}
