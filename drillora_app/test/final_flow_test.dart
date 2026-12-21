import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:drillora_app/main.dart';
import 'package:drillora_app/state/app_state.dart';
import 'package:drillora_app/utils/storage.dart';

String _summaryValue(WidgetTester tester, String key) {
  return tester
      .widget<Text>(find.byKey(ValueKey<String>('summary-$key')))
      .data!;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('loads saved bookmarks and checklist progress before first frame',
      (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageService.bookmarksKey: <String>['0'],
      StorageService.checklistsKey:
          '{"0":{"earthquake-01":true,"earthquake-02":true}}',
    });

    late StorageService storage;
    late AppState state;
    await tester.runAsync(() async {
      storage = await StorageService.create();
      state = await storage.loadAndBind();
    });
    addTearDown(storage.unbind);

    await tester.pumpWidget(
      DrilloraApp(state: state, storage: storage),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore Drills'));
    await tester.pumpAndSettle();

    expect(find.text('Drill Topics'), findsOneWidget);
    expect(_summaryValue(tester, 'bookmarked'), '1');
    expect(_summaryValue(tester, 'in-progress'), '1');
    expect(find.text('2/5 (40%)'), findsOneWidget);

    await tester.tap(find.text('Earthquake'));
    await tester.pumpAndSettle();
    expect(find.text('2/5 (40%)'), findsOneWidget);
    expect(find.text('In Progress'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsOneWidget);
  });

  testWidgets(
    'full flow supports bookmarking, checklist, reference and persistence',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      late StorageService storage;
      late AppState state;
      await tester.runAsync(() async {
        storage = await StorageService.create();
        state = await storage.loadAndBind();
      });
      addTearDown(storage.unbind);

      await tester.pumpWidget(
        DrilloraApp(state: state, storage: storage),
      );
      await tester.pumpAndSettle();

      expect(find.text('Drillora'), findsOneWidget);
      expect(find.text('Explore Drills'), findsOneWidget);
      await tester.tap(find.text('Explore Drills'));
      await tester.pumpAndSettle();
      expect(find.text('Drill Topics'), findsOneWidget);
      expect(find.text('0 of 6 drills completed'), findsOneWidget);

      final Finder earthquakeCard = find.ancestor(
        of: find.text('Earthquake'),
        matching: find.byType(Card),
      );
      await tester.tap(
        find.descendant(
          of: earthquakeCard,
          matching: find.byIcon(Icons.star_border),
        ),
      );
      await tester.pump();
      expect(state.isBookmarked(0), true);
      expect(_summaryValue(tester, 'bookmarked'), '1');

      await tester.tap(find.text('Earthquake'));
      await tester.pumpAndSettle();
      expect(find.text('Examples'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);

      await tester.ensureVisible(find.text('Open Drill Checklist'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open Drill Checklist'));
      await tester.pumpAndSettle();
      expect(find.text('0/5 (0%)'), findsOneWidget);

      await tester.tap(
        find.text('Drop to the floor and cover your head and neck.'),
      );
      await tester.pumpAndSettle();
      expect(find.text('1/5 (20%)'), findsOneWidget);

      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      expect(find.text('1/5 (20%)'), findsOneWidget);
      expect(find.text('In Progress'), findsOneWidget);

      await tester.ensureVisible(find.text('Quick Reference'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quick Reference'));
      await tester.pumpAndSettle();
      expect(find.text('Quick Reference'), findsOneWidget);
      expect(find.text('Key Points'), findsOneWidget);
      expect(find.text('Earthquake'), findsOneWidget);

      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      expect(find.text('Examples'), findsOneWidget);
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      expect(find.text('Drill Topics'), findsOneWidget);

      expect(_summaryValue(tester, 'bookmarked'), '1');
      expect(_summaryValue(tester, 'in-progress'), '1');
      expect(_summaryValue(tester, 'completed'), '0');

      await tester.tap(
        find.byKey(const ValueKey<String>('status-filter-Bookmarked')),
      );
      await tester.pump();
      expect(find.text('Earthquake'), findsOneWidget);
      expect(find.text('Fire'), findsNothing);
      expect(find.byIcon(Icons.star), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getStringList(StorageService.bookmarksKey),
        <String>['0'],
      );
      final Object? savedChecklists = jsonDecode(
        prefs.getString(StorageService.checklistsKey)!,
      );
      expect(
        savedChecklists,
        <String, dynamic>{
          '0': <String, dynamic>{'earthquake-01': true},
        },
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      late StorageService reloadedStorage;
      late AppState reloadedState;
      await tester.runAsync(() async {
        reloadedStorage = await StorageService.create();
        reloadedState = await reloadedStorage.loadAndBind();
      });
      addTearDown(reloadedStorage.unbind);

      expect(reloadedState.isBookmarked(0), true);
      expect(reloadedState.isChecklistItemDone(0, 'earthquake-01'), true);

      await tester.pumpWidget(
        DrilloraApp(state: reloadedState, storage: reloadedStorage),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Explore Drills'));
      await tester.pumpAndSettle();

      expect(_summaryValue(tester, 'bookmarked'), '1');
      expect(_summaryValue(tester, 'in-progress'), '1');
      expect(find.text('1/5 (20%)'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('status-filter-Bookmarked')),
      );
      await tester.pump();
      expect(find.text('Earthquake'), findsOneWidget);
      expect(find.text('Fire'), findsNothing);

      await tester.tap(find.text('Earthquake'));
      await tester.pumpAndSettle();
      expect(find.text('1/5 (20%)'), findsOneWidget);
      expect(find.text('In Progress'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}
