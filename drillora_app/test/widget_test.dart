import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drillora_app/main.dart';
import 'package:drillora_app/state/app_state.dart';

void main() {
  testWidgets('welcome screen shows branding and explore button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(DrilloraApp(appState: AppState()));

    expect(find.text('Drillora'), findsOneWidget);
    expect(find.text('Know the steps before the emergency'), findsOneWidget);
    expect(find.text('Explore Drills'), findsOneWidget);
    expect(find.byIcon(Icons.health_and_safety_rounded), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('tapping Explore Drills opens the topic list', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(DrilloraApp(appState: AppState()));

    await tester.tap(find.text('Explore Drills'));
    await tester.pumpAndSettle();

    expect(find.text('Earthquake'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
  });
}
