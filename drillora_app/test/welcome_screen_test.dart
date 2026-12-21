import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drillora_app/screens/welcome_screen.dart';

void main() {
  testWidgets('shows Drillora branding and explore button', (
    WidgetTester tester,
  ) async {
    bool explored = false;
    await tester.pumpWidget(
      MaterialApp(home: WelcomeScreen(onExplore: () => explored = true)),
    );

    expect(find.text('Drillora'), findsOneWidget);
    expect(find.text('Know the steps before the emergency'), findsOneWidget);
    expect(find.text('Explore Drills'), findsOneWidget);
    expect(find.byIcon(Icons.shield), findsOneWidget);

    await tester.tap(find.text('Explore Drills'));
    expect(explored, true);
  });
}
