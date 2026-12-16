import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sudoblock/features/falling_blocks/domain/falling_piece.dart';
import 'package:sudoblock/features/falling_blocks/presentation/cubit/falling_cubit.dart';

FallingCubit make() => FallingCubit(random: Random(4), autoTick: false);

void main() {
  test('tick moves the piece down one row', () {
    final cubit = make();
    final row = cubit.state.current!.row;
    cubit.tick();
    expect(cubit.state.current!.row, row + 1);
  });

  test('left and right are blocked by the walls', () {
    final cubit = make();
    for (var i = 0; i < 20; i++) {
      cubit.moveLeft();
    }
    expect(cubit.state.current!.col, 0);
    for (var i = 0; i < 20; i++) {
      cubit.moveRight();
    }
    final p = cubit.state.current!;
    expect(p.col + p.width, 9);
  });

  test('hard drop locks the piece and spawns the next one', () {
    final cubit = make();
    final next = cubit.state.next;
    cubit.hardDrop();
    expect(cubit.state.score, greaterThan(0));
    expect(cubit.state.current!.row, 0);
    expect(cubit.state.current!.colorIndex, next.colorIndex);
  });

  test('stacking pieces in the same column ends the game', () {
    final cubit = make();
    var guard = 0;
    while (!cubit.state.isGameOver && guard++ < 200) {
      cubit.hardDrop();
    }
    expect(cubit.state.isGameOver, isTrue);
    expect(cubit.state.bestScore, cubit.state.score);
    cubit.restart();
    expect(cubit.state.isGameOver, isFalse);
    expect(cubit.state.score, 0);
    expect(cubit.state.bestScore, greaterThan(0));
  });

  test('rotation changes the piece shape without leaving the board', () {
    final cubit = make();
    for (var i = 0; i < 8; i++) {
      cubit.rotate();
      final p = cubit.state.current!;
      expect(p.col, greaterThanOrEqualTo(0));
      expect(p.col + p.width, lessThanOrEqualTo(9));
    }
  });

  test('pause freezes the game until resumed', () {
    final cubit = make();
    final row = cubit.state.current!.row;
    final col = cubit.state.current!.col;
    cubit.pause();
    expect(cubit.state.isPaused, isTrue);
    cubit.tick();
    cubit.moveLeft();
    cubit.hardDrop();
    expect(cubit.state.current!.row, row);
    expect(cubit.state.current!.col, col);
    expect(cubit.state.score, 0);
    cubit.togglePause();
    expect(cubit.state.isPaused, isFalse);
    cubit.tick();
    expect(cubit.state.current!.row, row + 1);
  });

  test('restart from the pause menu starts a fresh, unpaused game', () {
    final cubit = make();
    cubit.hardDrop();
    cubit.pause();
    expect(cubit.state.score, greaterThan(0));
    cubit.restart();
    expect(cubit.state.isPaused, isFalse);
    expect(cubit.state.score, 0);
    expect(cubit.state.bestScore, greaterThan(0));
  });

  test('colors are random and independent of the shape', () {
    final colors = <int>{};
    final generator = FallingShapeGenerator(Random(9));
    final byShape = <int, Set<int>>{};
    for (var i = 0; i < 300; i++) {
      final shape = generator.next();
      colors.add(shape.colorIndex);
      byShape.putIfAbsent(shape.cells.length, () => {}).add(shape.colorIndex);
    }
    expect(colors.length, 6);
    expect(byShape[3]!.length, greaterThan(1));
  });
}
