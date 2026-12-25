import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drillora_app/main.dart';

void main() {
  testWidgets('welcome screen shows branding and explore button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DrilloraApp());

    expect(find.text('Drillora'), findsOneWidget);
    expect(find.text('Know the steps before the emergency'), findsOneWidget);
    expect(find.text('Explore Drills'), findsOneWidget);
    expect(find.byIcon(Icons.health_and_safety_rounded), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('tapping Explore Drills shows the placeholder message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DrilloraApp());

    await tester.tap(find.text('Explore Drills'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Drill library is coming soon.'), findsOneWidget);
  });
}
