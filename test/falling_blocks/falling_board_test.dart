import 'package:flutter_test/flutter_test.dart';
import 'package:sudoblock/features/falling_blocks/domain/falling_board.dart';
import 'package:sudoblock/features/falling_blocks/domain/falling_piece.dart';

ActivePiece piece(List<FallingCell> cells, int row, int col) =>
    ActivePiece(cells, 0, row, col);

List<FallingCell> line(int n) => [for (var c = 0; c < n; c++) (row: 0, col: c)];

void main() {
  test('fits rejects walls, floor and occupied cells', () {
    final board = FallingBoard.empty();
    expect(board.fits(line(3), 0, 7), isFalse);
    expect(board.fits(line(3), FallingBoard.rows, 0), isFalse);
    expect(board.fits(line(3), 0, 0), isTrue);
    final locked = board.lock(piece(line(3), 14, 0)).board;
    expect(locked.fits(line(1), 14, 2), isFalse);
  });

  test('landingRow stops on the floor and on stacked blocks', () {
    final board = FallingBoard.empty();
    expect(board.landingRow(line(2), 0, 0), FallingBoard.rows - 1);
    final stacked = board.lock(piece(line(2), 14, 0)).board;
    expect(stacked.landingRow(line(2), 0, 0), FallingBoard.rows - 2);
  });

  test('a full row clears and rows above fall down', () {
    var board = FallingBoard.empty();
    board = board.lock(piece(line(1), 13, 0)).board;
    board = board.lock(piece(line(5), 14, 0)).board;
    final result = board.lock(piece(line(4), 14, 5));
    expect(result.cleared, 1);
    expect(result.board.at(14, 0), isNot(0));
    expect(result.board.at(13, 0), 0);
    expect(result.board.at(14, 1), 0);
  });

  test('rotation keeps shape size and stays normalised', () {
    for (final shape in fallingCatalogue) {
      final p = ActivePiece(shape.cells, shape.colorIndex, 3, 3);
      var r = p;
      for (var i = 0; i < 4; i++) {
        r = r.rotated();
        expect(r.cells.length, shape.cells.length);
        expect(r.cells.map((c) => c.row).reduce((a, b) => a < b ? a : b), 0);
        expect(r.cells.map((c) => c.col).reduce((a, b) => a < b ? a : b), 0);
      }
    }
  });

  test('no catalogue piece has four cells', () {
    expect(fallingCatalogue.every((s) => s.cells.length != 4), isTrue);
  });
}
