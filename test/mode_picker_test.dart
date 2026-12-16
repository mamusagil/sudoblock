import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sudoblock/app.dart';
import 'package:sudoblock/core/premium/purchase_service.dart';

/// The falling game owns a periodic timer, so pumpAndSettle would never end.
Future<void> settleRoute(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('mode picker opens both games', (tester) async {
    SharedPreferences.setMockInitialValues({'premium_unlocked': true});
    await tester.pumpWidget(const SudoBlockApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Falling blocks'));
    await settleRoute(tester);
    expect(find.text('Falling Blocks'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settleRoute(tester);

    await tester.tap(find.text('Place blocks'));
    await tester.pumpAndSettle();
    expect(find.text('SudoBlock'), findsWidgets);
  });

  testWidgets('settings sheet switches language, theme and shows rules', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SudoBlockApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await settleRoute(tester);
    expect(find.byType(Switch), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await settleRoute(tester);
    expect(
      Theme.of(tester.element(find.byType(Switch))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.text('English'));
    await settleRoute(tester);
    await tester.tap(find.text('Türkçe').last);
    await settleRoute(tester);
    expect(find.text('Ayarlar'), findsWidgets);
    expect(find.text('Koyu tema'), findsOneWidget);

    await tester.tap(find.text('Oyun kuralları'));
    await settleRoute(tester);
    expect(find.textContaining('Blokları yerleştir'), findsOneWidget);
  });

  testWidgets('pause button in falling game opens the pause menu', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'premium_unlocked': true});
    await tester.pumpWidget(const SudoBlockApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Falling blocks'));
    await settleRoute(tester);
    expect(find.byIcon(Icons.settings_outlined), findsNothing);
    await tester.tap(find.byIcon(Icons.pause_rounded));
    await settleRoute(tester);
    expect(find.text('Resume'), findsOneWidget);
    expect(find.text('Restart game'), findsOneWidget);
    expect(find.text('Leave game'), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
  });

  testWidgets('pause menu in place-blocks mode resumes and leaves', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SudoBlockApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Place blocks'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    await tester.tap(find.byIcon(Icons.pause_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Resume'), findsOneWidget);
    expect(find.text('Restart game'), findsOneWidget);

    await tester.tap(find.text('Resume'));
    await tester.pumpAndSettle();
    expect(find.text('Resume'), findsNothing);

    await tester.tap(find.byIcon(Icons.pause_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave game'));
    await tester.pumpAndSettle();
    expect(find.text('Place blocks'), findsOneWidget);
  });

  testWidgets('falling blocks is locked until Premium is bought', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const SudoBlockApp(purchaseService: FakePurchaseService()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Falling blocks'));
    await tester.pumpAndSettle();
    expect(find.text('SudoBlock Premium'), findsOneWidget);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Falling Blocks'), findsNothing);

    await tester.tap(find.text('Falling blocks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlock Premium'));
    await tester.pumpAndSettle();
    expect(find.text('Test purchase'), findsOneWidget);
    await tester.tap(find.text('Unlock'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Falling Blocks'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('premium_unlocked'), isTrue);
  });

  testWidgets('place blocks card shows the free games left', (tester) async {
    SharedPreferences.setMockInitialValues({'premium_free_games_used': 4});
    await tester.pumpWidget(
      const SudoBlockApp(purchaseService: FakePurchaseService()),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 free games left'), findsOneWidget);
  });

  testWidgets('place blocks shows the paywall after 5 free games', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'premium_free_games_used': 5});
    await tester.pumpWidget(
      const SudoBlockApp(purchaseService: FakePurchaseService()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Place blocks'));
    await tester.pumpAndSettle();
    expect(find.text('SudoBlock Premium'), findsOneWidget);
  });
}
