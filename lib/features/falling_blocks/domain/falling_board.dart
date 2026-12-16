import 'falling_piece.dart';

/// Immutable 9x15 well. A cell is 0 when empty, otherwise colorIndex + 1.
class FallingBoard {
  FallingBoard._(this._cells);

  factory FallingBoard.empty() => FallingBoard._(List.filled(cols * rows, 0));

  /// Nine columns, like a Sudoku row.
  static const int cols = 9;
  static const int rows = 15;

  final List<int> _cells;

  int at(int row, int col) => _cells[row * cols + col];

  bool fits(List<FallingCell> cells, int row, int col) {
    for (final cell in cells) {
      final r = row + cell.row;
      final c = col + cell.col;
      if (r < 0 || r >= rows || c < 0 || c >= cols) return false;
      if (_cells[r * cols + c] != 0) return false;
    }
    return true;
  }

  /// The row a piece at ([row], [col]) would rest on if dropped straight down.
  int landingRow(List<FallingCell> cells, int row, int col) {
    var r = row;
    while (fits(cells, r + 1, col)) {
      r++;
    }
    return r;
  }

  /// Fixes the piece in place and removes completed rows.
  ({FallingBoard board, int cleared}) lock(ActivePiece piece) {
    final cells = List<int>.of(_cells);
    for (final c in piece.cells) {
      cells[(piece.row + c.row) * cols + piece.col + c.col] =
          piece.colorIndex + 1;
    }

    final kept = <List<int>>[];
    for (var r = 0; r < rows; r++) {
      final line = cells.sublist(r * cols, (r + 1) * cols);
      if (line.any((v) => v == 0)) kept.add(line);
    }
    final cleared = rows - kept.length;
    final result = <int>[
      ...List.filled(cleared * cols, 0),
      for (final line in kept) ...line,
    ];
    return (board: FallingBoard._(result), cleared: cleared);
  }
}
