import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drillora_app/main.dart';
import 'package:drillora_app/state/app_state.dart';

void main() {
  testWidgets('navigates through all screens and back', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(DrilloraApp(state: AppState()));

    await tester.tap(find.text('Explore Drills'));
    await tester.pumpAndSettle();
    expect(find.text('Drill Topics'), findsOneWidget);

    await tester.tap(find.text('Earthquake'));
    await tester.pumpAndSettle();
    expect(find.text('Examples'), findsOneWidget);

    await tester.ensureVisible(find.text('Open Drill Checklist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Drill Checklist'));
    await tester.pumpAndSettle();
    expect(
      find.text('Drop to the floor and cover your head and neck.'),
      findsOneWidget,
    );

    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(find.text('Examples'), findsOneWidget);

    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(find.text('Drill Topics'), findsOneWidget);
  });
}
