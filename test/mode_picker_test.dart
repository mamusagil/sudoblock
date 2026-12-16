import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudoblock/app.dart';

/// The falling game owns a periodic timer, so pumpAndSettle would never end.
Future<void> settleRoute(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('mode picker opens both games', (tester) async {
    await tester.pumpWidget(const SudoBlockApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Falling blocks'));
    await settleRoute(tester);
    expect(find.text('Falling Blocks'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await settleRoute(tester);

    await tester.tap(find.text('Place blocks'));
    await tester.pumpAndSettle();
    expect(find.text('SudoBlock'), findsWidgets);
  });
}
