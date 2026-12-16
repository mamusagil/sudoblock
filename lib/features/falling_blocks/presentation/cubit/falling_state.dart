import '../../domain/falling_board.dart';
import '../../domain/falling_piece.dart';

class FallingState {
  const FallingState({
    required this.board,
    required this.current,
    required this.next,
    this.score = 0,
    this.lines = 0,
    this.bestScore = 0,
    this.isGameOver = false,
    this.isPaused = false,
  });

  final FallingBoard board;
  final ActivePiece? current;
  final FallingShape next;
  final int score;
  final int lines;
  final int bestScore;
  final bool isGameOver;
  final bool isPaused;

  int get level => lines ~/ 8 + 1;

  FallingState copyWith({
    FallingBoard? board,
    ActivePiece? current,
    bool clearCurrent = false,
    FallingShape? next,
    int? score,
    int? lines,
    int? bestScore,
    bool? isGameOver,
    bool? isPaused,
  }) {
    return FallingState(
      board: board ?? this.board,
      current: clearCurrent ? null : (current ?? this.current),
      next: next ?? this.next,
      score: score ?? this.score,
      lines: lines ?? this.lines,
      bestScore: bestScore ?? this.bestScore,
      isGameOver: isGameOver ?? this.isGameOver,
      isPaused: isPaused ?? this.isPaused,
    );
  }
}
