import 'falling_piece.dart';

/// Immutable 9x21 well: three 3x3 boxes wide and seven boxes tall. A cell is 0 when empty, otherwise colorIndex + 1.
class FallingBoard {
  FallingBoard._(this._cells);

  factory FallingBoard.empty() => FallingBoard._(List.filled(cols * rows, 0));

  /// Nine columns, like a Sudoku row.
  static const int cols = 9;
  static const int rows = 21;
  static const int boxSize = 3;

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

  /// Fixes the piece in place, then repeatedly clears full rows and full
  /// aligned 3x3 boxes. After each clear every column settles on its own, so
  /// chains can follow. [cleared] counts every row and box removed.
  ({FallingBoard board, int cleared}) lock(ActivePiece piece) {
    final cells = List<int>.of(_cells);
    for (final c in piece.cells) {
      cells[(piece.row + c.row) * cols + piece.col + c.col] =
          piece.colorIndex + 1;
    }

    var total = 0;
    while (true) {
      final toClear = <int>{};
      var groups = 0;

      for (var r = 0; r < rows; r++) {
        final row = [for (var c = 0; c < cols; c++) r * cols + c];
        if (row.every((i) => cells[i] != 0)) {
          toClear.addAll(row);
          groups++;
        }
      }
      for (var br = 0; br < rows; br += boxSize) {
        for (var bc = 0; bc < cols; bc += boxSize) {
          final box = [
            for (var r = 0; r < boxSize; r++)
              for (var c = 0; c < boxSize; c++) (br + r) * cols + bc + c,
          ];
          if (box.every((i) => cells[i] != 0)) {
            toClear.addAll(box);
            groups++;
          }
        }
      }

      if (groups == 0) break;
      total += groups;
      for (final i in toClear) {
        cells[i] = 0;
      }
      _settleColumns(cells);
    }
    return (board: FallingBoard._(cells), cleared: total);
  }

  /// Drops every column's cells to the bottom, independently of the others.
  static void _settleColumns(List<int> cells) {
    for (var c = 0; c < cols; c++) {
      final column = <int>[
        for (var r = rows - 1; r >= 0; r--)
          if (cells[r * cols + c] != 0) cells[r * cols + c],
      ];
      for (var r = rows - 1, i = 0; r >= 0; r--, i++) {
        cells[r * cols + c] = i < column.length ? column[i] : 0;
      }
    }
  }
}
