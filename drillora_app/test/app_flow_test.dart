import 'package:drillora_app/main.dart';
import 'package:drillora_app/screens/checklist_screen.dart';
import 'package:drillora_app/screens/reference_screen.dart';
import 'package:drillora_app/screens/topic_detail_screen.dart';
import 'package:drillora_app/screens/topic_list_screen.dart';
import 'package:drillora_app/screens/welcome_screen.dart';
import 'package:drillora_app/utils/storage.dart';
import 'package:drillora_app/widgets/bookmark_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String summaryValue(WidgetTester tester, String id) {
    final finder = find.byKey(ValueKey('summary-$id-value'));
    expect(finder, findsOneWidget);
    return tester.widget<Text>(finder).data ?? '';
  }

  Finder bookmarkFor(String title) {
    return find.descendant(
      of: find
          .ancestor(of: find.text(title), matching: find.byType(Card))
          .first,
      matching: find.byType(BookmarkButton),
    );
  }

  testWidgets('full app flow loads, shares, updates, and persists state', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      AppStorage.bookmarksKey: '[2]',
      AppStorage.checklistsKey: '{"1":{"earthquake-1":true}}',
    });

    final appState = await AppStorage.loadAppState();
    await tester.pumpWidget(DrilloraApp(appState: appState));

    expect(find.byType(WelcomeScreen), findsOneWidget);
    await tester.tap(find.text('Explore Drills'));
    await tester.pumpAndSettle();

    expect(find.byType(TopicListScreen), findsOneWidget);
    expect(summaryValue(tester, 'total'), '6');
    expect(summaryValue(tester, 'bookmarked'), '1');
    expect(summaryValue(tester, 'inProgress'), '1');
    expect(summaryValue(tester, 'completed'), '0');
    expect(find.text('0 of 6 drills completed'), findsOneWidget);
    expect(
      find.descendant(
        of: bookmarkFor('Fire'),
        matching: find.byIcon(Icons.star_rounded),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Fire'));
    await tester.pumpAndSettle();

    expect(find.byType(TopicDetailScreen), findsOneWidget);
    expect(find.text('Open Drill Checklist'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(BookmarkButton),
        matching: find.byIcon(Icons.star_rounded),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Quick Reference'));
    await tester.pumpAndSettle();
    expect(find.byType(ReferenceScreen), findsOneWidget);
    expect(find.text('Phase Summary'), findsOneWidget);
    expect(find.text('Key Points'), findsOneWidget);
    expect(find.text('Fire'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(TopicDetailScreen), findsOneWidget);

    await tester.tap(find.text('Open Drill Checklist'));
    await tester.pumpAndSettle();
    expect(find.byType(ChecklistScreen), findsOneWidget);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    expect(appState.isChecklistItemDone(2, 'fire-1'), isTrue);
    expect(find.text('1/5 completed'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(TopicDetailScreen), findsOneWidget);
    expect(find.text('1/5 completed'), findsOneWidget);
    expect(find.text('In Progress'), findsOneWidget);

    await tester.tap(find.byType(BookmarkButton));
    await tester.pump();
    expect(appState.isBookmarked(2), isFalse);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(TopicListScreen), findsOneWidget);
    expect(summaryValue(tester, 'bookmarked'), '0');
    expect(summaryValue(tester, 'inProgress'), '2');
    expect(
      find.descendant(
        of: bookmarkFor('Fire'),
        matching: find.byIcon(Icons.star_border_rounded),
      ),
      findsOneWidget,
    );

    await tester.tap(bookmarkFor('Fire'));
    await tester.pump();
    expect(summaryValue(tester, 'bookmarked'), '1');
    expect(
      find.descendant(
        of: bookmarkFor('Fire'),
        matching: find.byIcon(Icons.star_rounded),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('status-filter-Bookmarked')));
    await tester.pump();
    expect(find.text('Fire'), findsOneWidget);
    expect(find.text('Earthquake'), findsNothing);

    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    final reloaded = await AppStorage.loadAppState();
    expect(reloaded.isBookmarked(2), isTrue);
    expect(reloaded.isChecklistItemDone(1, 'earthquake-1'), isTrue);
    expect(reloaded.isChecklistItemDone(2, 'fire-1'), isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(DrilloraApp(appState: reloaded));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    await tester.tap(find.text('Explore Drills'));
    await tester.pumpAndSettle();
    expect(find.byType(TopicListScreen), findsOneWidget);
    expect(summaryValue(tester, 'total'), '6');
    expect(summaryValue(tester, 'bookmarked'), '1');
    expect(summaryValue(tester, 'inProgress'), '2');
    expect(summaryValue(tester, 'completed'), '0');
    expect(find.text('1/5 completed'), findsNWidgets(2));
  });
}
