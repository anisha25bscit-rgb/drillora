import 'package:drillora_app/data/sample_topics.dart';
import 'package:drillora_app/screens/topic_detail_screen.dart';
import 'package:drillora_app/screens/topic_list_screen.dart';
import 'package:drillora_app/theme/app_theme.dart';
import 'package:drillora_app/utils/storage.dart';
import 'package:drillora_app/widgets/bookmark_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('bookmark toggle on topic list persists to SharedPreferences', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final appState = await AppStorage.loadAppState();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: TopicListScreen(appState: appState),
      ),
    );

    expect(find.byType(BookmarkButton), findsNWidgets(sampleTopics.length));
    final firstButton = find.byType(BookmarkButton).first;
    expect(tester.getSize(firstButton).width, greaterThanOrEqualTo(44));
    expect(tester.getSize(firstButton).height, greaterThanOrEqualTo(44));
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(6));

    await tester.tap(find.byIcon(Icons.star_border_rounded).first);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );

    expect(appState.isBookmarked(1), isTrue);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AppStorage.bookmarksKey), '[1]');

    final reloaded = await AppStorage.loadAppState();
    expect(reloaded.isBookmarked(1), isTrue);
  });

  testWidgets('bookmark toggle on topic detail persists and restores state', (
    WidgetTester tester,
  ) async {
    final appState = await AppStorage.loadAppState();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: TopicDetailScreen(
          topic: sampleTopics.first,
          appState: appState,
        ),
      ),
    );

    expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.star_border_rounded));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );

    expect(appState.isBookmarked(1), isTrue);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AppStorage.bookmarksKey), '[1]');

    final reloaded = await AppStorage.loadAppState();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: TopicDetailScreen(
          topic: sampleTopics.first,
          appState: reloaded,
        ),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.star_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star_rounded));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );

    expect(reloaded.isBookmarked(1), isFalse);
    expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);
    expect(prefs.getString(AppStorage.bookmarksKey), '[]');
  });
}
