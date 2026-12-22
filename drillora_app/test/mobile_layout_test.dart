import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:drillora_app/data/sample_topics.dart';
import 'package:drillora_app/screens/checklist_screen.dart';
import 'package:drillora_app/screens/reference_screen.dart';
import 'package:drillora_app/screens/topic_detail_screen.dart';
import 'package:drillora_app/screens/topic_list_screen.dart';
import 'package:drillora_app/screens/welcome_screen.dart';
import 'package:drillora_app/state/app_state.dart';
import 'package:drillora_app/theme/app_theme.dart';

Widget _phoneApp(Widget home) {
  return MaterialApp(
    theme: AppTheme.theme,
    builder: (BuildContext context, Widget? child) {
      final MediaQueryData media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      );
    },
    home: home,
  );
}

void main() {
  testWidgets('welcome screen scrolls on a short phone viewport', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 360));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    bool explored = false;

    await tester.pumpWidget(
      MaterialApp(home: WelcomeScreen(onExplore: () => explored = true)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Explore Drills'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore Drills'));
    expect(explored, true);
  });

  testWidgets('topic list filters scroll horizontally on a phone viewport', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(home: TopicListScreen(state: AppState())),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const ValueKey<String>('status-filter-scroll')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('category-filter-scroll')),
      findsOneWidget,
    );
    final Rect firstTopicRect = tester.getRect(find.text('Cyclone').first);
    expect(firstTopicRect.top, lessThan(640));

    final Finder weatherChip = find.byKey(
      const ValueKey<String>('category-filter-Weather Hazard'),
    );
    await tester.ensureVisible(weatherChip);
    await tester.pumpAndSettle();
    await tester.tap(weatherChip);
    await tester.pump();
    final FilterChip selectedChip = tester.widget<FilterChip>(weatherChip);
    expect(selectedChip.selected, isTrue);
    expect(find.text('Cyclone'), findsOneWidget);
    expect(find.text('Earthquake'), findsNothing);
  });

  testWidgets('core screens fit a phone viewport with large text', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final List<Widget> screens = <Widget>[
      WelcomeScreen(onExplore: () {}),
      TopicListScreen(state: AppState()),
      TopicDetailScreen(
        topic: sampleTopics.first,
        topicId: 0,
        state: AppState(),
      ),
      ChecklistScreen(
        topic: sampleTopics.first,
        topicId: 0,
        state: AppState(),
      ),
      ReferenceScreen(topic: sampleTopics.first),
    ];

    for (final Widget screen in screens) {
      await tester.pumpWidget(_phoneApp(screen));
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: '${screen.runtimeType} overflowed on a phone viewport',
      );
    }
  });
}
