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
    final locked = board.lock(piece(line(3), FallingBoard.rows - 1, 0)).board;
    expect(locked.fits(line(1), FallingBoard.rows - 1, 2), isFalse);
  });

  test('landingRow stops on the floor and on stacked blocks', () {
    final board = FallingBoard.empty();
    expect(board.landingRow(line(2), 0, 0), FallingBoard.rows - 1);
    final stacked = board.lock(piece(line(2), FallingBoard.rows - 1, 0)).board;
    expect(stacked.landingRow(line(2), 0, 0), FallingBoard.rows - 2);
  });

  test('a full row clears and rows above fall down', () {
    var board = FallingBoard.empty();
    board = board.lock(piece(line(1), FallingBoard.rows - 2, 0)).board;
    board = board.lock(piece(line(5), FallingBoard.rows - 1, 0)).board;
    final result = board.lock(piece(line(4), FallingBoard.rows - 1, 5));
    expect(result.cleared, 1);
    expect(result.board.at(FallingBoard.rows - 1, 0), isNot(0));
    expect(result.board.at(FallingBoard.rows - 2, 0), 0);
    expect(result.board.at(FallingBoard.rows - 1, 1), 0);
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

  test('a full 3x3 box clears even when no row is full', () {
    final box = [
      for (var r = 0; r < 3; r++)
        for (var c = 0; c < 3; c++) (row: r, col: c),
    ];
    final result = FallingBoard.empty().lock(
      piece(box, FallingBoard.rows - 3, 3),
    );
    expect(result.cleared, 1);
    expect(result.board.at(FallingBoard.rows - 1, 3), 0);
  });

  test('misaligned 3x3 blocks do not clear as a box', () {
    final box = [
      for (var r = 0; r < 3; r++)
        for (var c = 0; c < 3; c++) (row: r, col: c),
    ];
    final result = FallingBoard.empty().lock(
      piece(box, FallingBoard.rows - 4, 0),
    );
    expect(result.cleared, 0);
  });

  test('after a clear every column drops on its own', () {
    final last = FallingBoard.rows - 1;
    var board = FallingBoard.empty();
    board = board.lock(piece(line(1), last - 3, 0)).board;
    board = board.lock(piece(line(1), last - 5, 5)).board;
    final box = [
      for (var r = 0; r < 3; r++)
        for (var c = 0; c < 3; c++) (row: r, col: c),
    ];
    final result = board.lock(piece(box, last - 2, 0));
    expect(result.cleared, 1);
    expect(result.board.at(last, 0), isNot(0));
    expect(result.board.at(last, 5), isNot(0));
    expect(result.board.at(last - 3, 0), 0);
  });

  test('a clear can trigger a chain through column gravity', () {
    final last = FallingBoard.rows - 1;
    final stack = [
      for (var r = 0; r < 3; r++)
        for (var c = 0; c < 3; c++) (row: r, col: c),
    ];
    var board = FallingBoard.empty();
    board = board.lock(piece(stack, last - 4, 0)).board;
    final result = board.lock(piece(line(9), last, 0));
    expect(result.cleared, 2);
    for (var c = 0; c < FallingBoard.cols; c++) {
      expect(result.board.at(last, c), 0);
    }
  });

  test('catalogue has no 4-cell piece and includes a 5-cell bar', () {
    expect(fallingCatalogue.every((s) => s.cells.length != 4), isTrue);
    expect(
      fallingCatalogue.any(
        (s) => s.cells.length == 5 && s.cells.every((c) => c.row == 0),
      ),
      isTrue,
    );
  });

  test('catalogue is the simple six-piece set', () {
    expect(fallingCatalogue.length, 6);
    expect(fallingCatalogue.every((s) => s.cells.length <= 5), isTrue);
  });
}
