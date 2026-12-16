import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sudoblock/core/premium/premium_cubit.dart';
import 'package:sudoblock/core/premium/purchase_service.dart';
import 'package:sudoblock/features/block_puzzle/presentation/cubit/block_puzzle_cubit.dart';
import 'package:sudoblock/features/block_puzzle/presentation/pages/block_puzzle_page.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sudoblock/l10n/app_localizations.dart';

void main() {
  test('placing a piece fills the slot, scores, and refills the tray', () {
    final cubit = BlockPuzzleCubit(random: Random(1));
    expect(cubit.state.tray.whereType<Object>().length, 3);

    for (var slot = 0; slot < 3; slot++) {
      var placed = false;
      for (var r = 0; r < 9 && !placed; r++) {
        for (var c = 0; c < 9 && !placed; c++) {
          placed = cubit.place(slot, r, c);
        }
      }
      expect(placed, isTrue);
    }
    expect(cubit.state.score, greaterThan(0));
    expect(cubit.state.tray.whereType<Object>().length, 3);
  });

  test('restart keeps the best score', () {
    final cubit = BlockPuzzleCubit(random: Random(2));
    cubit.place(0, 0, 0);
    final best = cubit.state.bestScore;
    expect(best, greaterThan(0));
    cubit.restart();
    expect(cubit.state.score, 0);
    expect(cubit.state.bestScore, best);
  });

  testWidgets('dragging a tray piece onto the board places it', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final cubit = BlockPuzzleCubit(random: Random(3));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider(
          create: (_) => PremiumCubit(const FakePurchaseService()),
          child: BlockPuzzlePage(cubit: cubit),
        ),
      ),
    );

    final draggable = find.byType(Draggable<int>).first;
    final start = tester.getCenter(draggable);
    final board = tester.getRect(find.byType(DragTarget<int>));
    final gesture = await tester.startGesture(start);
    await gesture.moveTo(board.center);
    await tester.pump();
    await gesture.moveTo(board.center + const Offset(0, 1));
    await gesture.up();
    await tester.pump();

    expect(cubit.state.score, greaterThan(0));
    final premium = tester
        .element(find.byType(BlockPuzzlePage))
        .read<PremiumCubit>();
    expect(premium.state.freeGamesUsed, 1);
  });

  testWidgets('a piece can be dropped on the bottom row', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final cubit = BlockPuzzleCubit(random: Random(3));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider(
          create: (_) => PremiumCubit(const FakePurchaseService()),
          child: BlockPuzzlePage(cubit: cubit),
        ),
      ),
    );

    final piece = cubit.state.tray[0]!;
    final zone = tester.getRect(find.byType(DragTarget<int>));
    final side = zone.width;
    final cell = side / 9;
    // The piece floats 56px above the finger, so the bottom row is reached
    // with the finger 56px below the board.
    final target = Offset(
      zone.left + piece.width * cell / 2,
      zone.top + side + 56,
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Draggable<int>).first),
    );
    await gesture.moveTo(zone.center);
    await tester.pump();
    await gesture.moveTo(target);
    await tester.pump();
    await gesture.up();
    await tester.pump();

    var bottomFilled = false;
    for (var c = 0; c < 9; c++) {
      bottomFilled = bottomFilled || cubit.state.board.isFilled(8, c);
    }
    expect(bottomFilled, isTrue);
  });
}
