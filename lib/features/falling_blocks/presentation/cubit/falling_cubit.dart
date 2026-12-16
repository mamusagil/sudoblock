import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/falling_board.dart';
import '../../domain/falling_piece.dart';
import 'falling_state.dart';

class FallingCubit extends Cubit<FallingState> {
  FallingCubit({Random? random, this._autoTick = true})
    : _generator = FallingShapeGenerator(random),
      super(_initial(FallingShapeGenerator(random))) {
    _start(bestScore: 0);
  }

  final FallingShapeGenerator _generator;
  final bool _autoTick;
  Timer? _timer;
  int _timerLevel = 0;

  static FallingState _initial(FallingShapeGenerator g) =>
      FallingState(board: FallingBoard.empty(), current: null, next: g.next());

  void _start({required int bestScore}) {
    final first = _generator.next();
    emit(
      FallingState(
        board: FallingBoard.empty(),
        current: ActivePiece.spawn(first, FallingBoard.cols),
        next: _generator.next(),
        bestScore: bestScore,
      ),
    );
    _schedule();
  }

  void restart() => _start(bestScore: state.bestScore);

  Duration get _interval =>
      Duration(milliseconds: max(120, 700 - (state.level - 1) * 70));

  void _schedule() {
    _timer?.cancel();
    _timer = null;
    if (!_autoTick || state.isGameOver || state.isPaused) return;
    _timerLevel = state.level;
    _timer = Timer.periodic(_interval, (_) => tick());
  }

  /// Advances the game by one step: the piece falls a row, or locks.
  void tick() {
    final piece = state.current;
    if (state.isGameOver || state.isPaused || piece == null) return;
    if (state.board.fits(piece.cells, piece.row + 1, piece.col)) {
      emit(state.copyWith(current: piece.moved(1, 0)));
    } else {
      _lock(piece);
    }
  }

  void _lock(ActivePiece piece) {
    final result = state.board.lock(piece);
    final lines = state.lines + result.cleared;
    final gained = piece.cells.length + result.cleared * result.cleared * 100;
    final score = state.score + gained;

    final spawned = ActivePiece.spawn(state.next, FallingBoard.cols);
    final over = !result.board.fits(spawned.cells, spawned.row, spawned.col);

    emit(
      FallingState(
        board: result.board,
        current: over ? null : spawned,
        next: _generator.next(),
        score: score,
        lines: lines,
        bestScore: max(state.bestScore, score),
        isGameOver: over,
      ),
    );
    if (over) {
      _timer?.cancel();
      _timer = null;
    } else if (state.level != _timerLevel) {
      _schedule();
    }
  }

  void pause() {
    if (state.isGameOver || state.isPaused) return;
    _timer?.cancel();
    _timer = null;
    emit(state.copyWith(isPaused: true));
  }

  void resume() {
    if (state.isGameOver || !state.isPaused) return;
    emit(state.copyWith(isPaused: false));
    _schedule();
  }

  void togglePause() => state.isPaused ? resume() : pause();

  void moveLeft() => _shift(-1);
  void moveRight() => _shift(1);

  void _shift(int dCol) {
    final piece = state.current;
    if (state.isGameOver || state.isPaused || piece == null) return;
    if (state.board.fits(piece.cells, piece.row, piece.col + dCol)) {
      emit(state.copyWith(current: piece.moved(0, dCol)));
    }
  }

  void rotate() {
    final piece = state.current;
    if (state.isGameOver || state.isPaused || piece == null) return;
    final turned = piece.rotated();
    for (final kick in const [0, -1, 1, -2, 2]) {
      if (state.board.fits(turned.cells, turned.row, turned.col + kick)) {
        emit(state.copyWith(current: turned.moved(0, kick)));
        return;
      }
    }
  }

  /// Moves the piece down one row for a small bonus, locking if it cannot.
  void softDrop() {
    final piece = state.current;
    if (state.isGameOver || state.isPaused || piece == null) return;
    if (state.board.fits(piece.cells, piece.row + 1, piece.col)) {
      emit(
        state.copyWith(
          current: piece.moved(1, 0),
          score: state.score + 1,
          bestScore: max(state.bestScore, state.score + 1),
        ),
      );
    } else {
      _lock(piece);
    }
  }

  void hardDrop() {
    final piece = state.current;
    if (state.isGameOver || state.isPaused || piece == null) return;
    final row = state.board.landingRow(piece.cells, piece.row, piece.col);
    _lock(piece.moved(row - piece.row, 0));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
