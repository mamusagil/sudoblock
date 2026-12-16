import 'dart:math';

typedef FallingCell = ({int row, int col});

/// Shape catalogue. This set deliberately uses 1-3 cell pieces and
/// 5-cell pentominoes only, with no 4-cell pieces.
const List<List<String>> _shapes = [
  ['#'],
  ['##'],
  ['###'],
  ['#.', '##'],
  ['#####'],
  ['##', '##', '#.'],
  ['#.#', '###'],
  ['###', '.#.', '.#.'],
  ['#..', '#..', '###'],
  ['#..', '##.', '.##'],
  ['##.', '.#.', '.##'],
  ['.#.', '###', '.#.'],
];

List<FallingCell> _normalise(Iterable<FallingCell> cells) {
  final minR = cells.map((c) => c.row).reduce(min);
  final minC = cells.map((c) => c.col).reduce(min);
  return [for (final c in cells) (row: c.row - minR, col: c.col - minC)];
}

List<FallingCell> _parse(List<String> rows) => [
      for (var r = 0; r < rows.length; r++)
        for (var c = 0; c < rows[r].length; c++)
          if (rows[r][c] == '#') (row: r, col: c),
    ];

class FallingShape {
  const FallingShape(this.cells, this.colorIndex);

  final List<FallingCell> cells;
  final int colorIndex;
}

final List<FallingShape> fallingCatalogue = [
  for (var i = 0; i < _shapes.length; i++)
    FallingShape(_parse(_shapes[i]), i % 6),
];

/// A shape in play: its current rotation, and where its top-left sits.
class ActivePiece {
  const ActivePiece(this.cells, this.colorIndex, this.row, this.col);

  factory ActivePiece.spawn(FallingShape shape, int boardCols) {
    final width = shape.cells.map((c) => c.col).reduce(max) + 1;
    return ActivePiece(shape.cells, shape.colorIndex, 0, (boardCols - width) ~/ 2);
  }

  final List<FallingCell> cells;
  final int colorIndex;
  final int row;
  final int col;

  int get width => cells.map((c) => c.col).reduce(max) + 1;
  int get height => cells.map((c) => c.row).reduce(max) + 1;

  ActivePiece moved(int dRow, int dCol) =>
      ActivePiece(cells, colorIndex, row + dRow, col + dCol);

  /// Rotated 90 degrees clockwise, kept roughly centred on the old position.
  ActivePiece rotated() {
    final next = _normalise([
      for (final c in cells) (row: c.col, col: -c.row),
    ]);
    final newW = next.map((c) => c.col).reduce(max) + 1;
    final newH = next.map((c) => c.row).reduce(max) + 1;
    return ActivePiece(
      next,
      colorIndex,
      max(0, row + (height - newH) ~/ 2),
      col + (width - newW) ~/ 2,
    );
  }
}

class FallingShapeGenerator {
  FallingShapeGenerator([Random? random]) : _random = random ?? Random();

  final Random _random;

  FallingShape next() =>
      fallingCatalogue[_random.nextInt(fallingCatalogue.length)];
}
