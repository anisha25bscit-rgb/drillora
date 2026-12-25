import 'package:drillora_app/main.dart';
import 'package:drillora_app/screens/checklist_screen.dart';
import 'package:drillora_app/screens/topic_detail_screen.dart';
import 'package:drillora_app/screens/topic_list_screen.dart';
import 'package:drillora_app/screens/welcome_screen.dart';
import 'package:drillora_app/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'navigates Welcome to TopicList to TopicDetail to Checklist and back',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1000, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final appState = AppState();
      await tester.pumpWidget(DrilloraApp(appState: appState));

      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);

      await tester.tap(find.text('Explore Drills'));
      await tester.pumpAndSettle();

      expect(find.byType(TopicListScreen), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);

      await tester.tap(find.text('Earthquake'));
      await tester.pumpAndSettle();

      expect(find.byType(TopicDetailScreen), findsOneWidget);
      expect(find.text('Key Points'), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);

      await tester.tap(find.text('Open Drill Checklist'));
      await tester.pumpAndSettle();

      expect(find.byType(ChecklistScreen), findsOneWidget);
      expect(find.text('Drill Checklist'), findsOneWidget);
      expect(find.text('0/5 completed'), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);

      await tester.tap(find.byType(Checkbox).first);
      await tester.pump();

      expect(appState.checklistProgress[1]?['earthquake-1'], isTrue);
      expect(find.text('1/5 completed'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(TopicDetailScreen), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(TopicListScreen), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
      expect(find.text('Explore Drills'), findsOneWidget);
    },
  );
}
