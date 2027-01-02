import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jinawi/data/mock_store_simulator.dart';
import 'package:jinawi/main.dart';
import 'package:jinawi/ui/jinawi_controller.dart';
import 'package:jinawi/ui/localization.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppI18n.language = AppI18n.indonesian;
    AppI18n.missedStrings.clear();
  });

  testWidgets(
      'language selector switches between Indonesian and English and persists',
      (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => JinawiController(),
        child: const JinawiApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_settings')));
    await tester.pumpAndSettle();

    final selector = find.byKey(const Key('language_selector'));
    await tester.scrollUntilVisible(
      selector,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Switch to English.
    await tester.tap(selector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    expect(AppI18n.isEnglish, isTrue);
    expect(find.text('Beranda'), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Analytics'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);

    var prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('language'), AppI18n.english);

    // Switch back to Indonesian.
    await tester.ensureVisible(selector);
    await tester.pumpAndSettle();
    await tester.tap(selector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bahasa Indonesia').last);
    await tester.pumpAndSettle();

    expect(AppI18n.language, AppI18n.indonesian);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
    expect(find.text('Bahasa'), findsOneWidget);

    prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('language'), AppI18n.indonesian);
  });

  testWidgets('saved language preference is restored on app start',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'language': AppI18n.english,
    });

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => JinawiController(),
        child: const JinawiApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(AppI18n.isEnglish, isTrue);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Beranda'), findsNothing);
  });

  testWidgets(
      'English mode renders all screens, dialogs and sheets without untranslated text or overflows',
      (tester) async {
    tester.view.physicalSize = const Size(414, 896);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final c = JinawiController();
    await c.setLanguage(AppI18n.english);
    AppI18n.missedStrings.clear();

    final errors = <String>[];
    var currentStep = 'init';
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      final info = details.informationCollector?.call() ?? const [];
      errors.add(
        '[$currentStep] ${details.exceptionAsString()}\n${info.join('\n')}',
      );
    };
    addTearDown(() => FlutterError.onError = previousOnError);

    Future<void> settle() async {
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
    }

    Future<void> dismissTop() async {
      await tester.binding.handlePopRoute();
      await settle();
    }

    try {
      await tester.pumpWidget(
        ChangeNotifierProvider.value(value: c, child: const JinawiApp()),
      );
      await settle();

      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      Future<void> visit(String route) async {
        currentStep = 'home-return';
        router.go('/home');
        await settle();
        currentStep = route;
        router.push(route);
        await settle();
      }

      Future<void> tapIcon(IconData icon, String label) async {
        currentStep = label;
        if (find.byIcon(icon).evaluate().isEmpty &&
            find.byType(Scrollable).evaluate().isNotEmpty) {
          await tester.scrollUntilVisible(
            find.byIcon(icon),
            260,
            scrollable: find.byType(Scrollable).last,
          );
          await settle();
        }
        final target = find.byIcon(icon).last;
        await tester.ensureVisible(target);
        await settle();
        await tester.tap(target, warnIfMissed: false);
        await settle();
      }

      // Main screens.
      for (final route in [
        '/analytics',
        '/procurement',
        '/history',
        '/settings',
        '/quote_compare',
        '/menu_recipes',
        '/recipe_detail/${c.recipes.first.id}',
        '/agent_workflow',
        '/ingredient_category/all',
        '/ingredient_stores/${MockStoreSimulator.catalogItems.first.key}',
        '/notifications',
        '/notification_detail/${c.notifications.first.id}',
        '/history_detail/${c.orderHistory.first.id}',
      ]) {
        await visit(route);
      }

      // Settings dialogs.
      await visit('/settings');
      for (final entry in <(IconData, String)>[
        (Icons.storefront_rounded, 'settings-business'),
        (Icons.contacts_rounded, 'settings-stores'),
      ]) {
        await tapIcon(entry.$1, entry.$2);
        await dismissTop();
      }
      await tapIcon(Icons.contacts_rounded, 'settings-stores');
      await tapIcon(Icons.edit_outlined, 'settings-store-edit');
      await dismissTop();
      await tapIcon(Icons.restart_alt_rounded, 'settings-store-reset');
      await dismissTop();
      await dismissTop();
      for (final entry in <(IconData, String)>[
        (Icons.notifications_rounded, 'settings-notifications'),
        (Icons.verified_user_rounded, 'settings-security'),
        (Icons.help_outline_rounded, 'settings-help'),
        (Icons.info_rounded, 'settings-about'),
        (Icons.description_rounded, 'settings-terms'),
        (Icons.privacy_tip_rounded, 'settings-privacy'),
        (Icons.restart_alt_rounded, 'settings-reset-data'),
      ]) {
        await tapIcon(entry.$1, entry.$2);
        await dismissTop();
      }

      // Menu & recipe bottom sheet.
      await visit('/menu_recipes');
      await tapIcon(Icons.add_rounded, 'menu-draft-sheet');
      await dismissTop();

      // Analytics profit trend bottom sheet.
      await visit('/analytics');
      await tapIcon(Icons.bar_chart_rounded, 'analytics-trend-sheet');
      await dismissTop();

      // Ingredient store sort/filter popups.
      await visit(
        '/ingredient_stores/${MockStoreSimulator.catalogItems.first.key}',
      );
      await tapIcon(Icons.swap_vert_rounded, 'stores-sort-popup');
      await dismissTop();
      await tapIcon(Icons.filter_alt_outlined, 'stores-filter-popup');
      await dismissTop();

      // Agent workflow tools sheet and saved-menu popup.
      await visit('/agent_workflow');
      await tapIcon(Icons.tune_rounded, 'agent-tools-sheet');
      await dismissTop();
      await tapIcon(Icons.menu_book_rounded, 'agent-recipes-popup');
      await dismissTop();

      final missed = AppI18n.missedStrings.toList()..sort();
      expect(
        missed,
        isEmpty,
        reason: 'Untranslated strings in English mode:\n${missed.join('\n')}',
      );
      expect(errors, isEmpty, reason: errors.join('\n'));
    } finally {
      FlutterError.onError = previousOnError;
    }
  });
}
