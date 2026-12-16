import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/premium/premium_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/sudoku_colors.dart';
import '../../../../core/widgets/block_painting.dart';
import '../../../../core/widgets/pause_menu.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../premium/paywall_page.dart';
import '../../domain/block_board.dart';
import '../../domain/block_piece.dart';
import '../cubit/block_puzzle_cubit.dart';
import '../cubit/block_puzzle_state.dart';

class BlockPuzzlePage extends StatelessWidget {
  const BlockPuzzlePage({super.key, this.cubit});

  /// Optional pre-built cubit (used by tests).
  final BlockPuzzleCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final existing = cubit;
    if (existing != null) {
      return BlocProvider.value(
        value: existing,
        child: const _BlockPuzzleView(),
      );
    }
    return BlocProvider(
      create: (_) => BlockPuzzleCubit(),
      child: const _BlockPuzzleView(),
    );
  }
}

class _Hover {
  const _Hover(this.piece, this.row, this.col, this.valid, this.clears);

  final BlockPiece piece;
  final int row;
  final int col;
  final bool valid;
  final Set<int> clears;
}

class _BlockPuzzleView extends StatefulWidget {
  const _BlockPuzzleView();

  @override
  State<_BlockPuzzleView> createState() => _BlockPuzzleViewState();
}

/// Extra drop area below the board; matches the finger offset of the drag.
const double _dropZoneExtra = 64;

class _BlockPuzzleViewState extends State<_BlockPuzzleView> {
  final GlobalKey _boardKey = GlobalKey();
  final ValueNotifier<_Hover?> _hover = ValueNotifier(null);
  bool _paused = false;

  /// Whether the current game has been counted against the free allowance.
  bool _counted = false;

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
  }

  ({int row, int col})? _cellFor(Offset feedbackTopLeft, double cell) {
    final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    final local = box.globalToLocal(feedbackTopLeft);
    return (row: (local.dy / cell).round(), col: (local.dx / cell).round());
  }

  void _updateHover(int slot, Offset topLeft, double cell) {
    final cubit = context.read<BlockPuzzleCubit>();
    final piece = cubit.state.tray[slot];
    final target = _cellFor(topLeft, cell);
    if (piece == null || target == null) return;
    final valid = cubit.canPlace(slot, target.row, target.col);
    final clears = valid
        ? cubit.state.board.previewClear(piece, target.row, target.col)
        : const <int>{};
    _hover.value = _Hover(piece, target.row, target.col, valid, clears);
  }

  void _drop(int slot, Offset topLeft, double cell) {
    final target = _cellFor(topLeft, cell);
    _hover.value = null;
    if (target == null) return;
    context.read<BlockPuzzleCubit>().place(slot, target.row, target.col);
  }

  /// Starts a new game, asking for Premium first when the free games are used.
  Future<void> _restart() async {
    final premium = context.read<PremiumCubit>();
    final cubit = context.read<BlockPuzzleCubit>();
    final navigator = Navigator.of(context);
    if (!premium.state.canStartPlaceGame) {
      final unlocked = await showPaywall(context);
      if (!unlocked) {
        await navigator.maybePop();
        return;
      }
    }
    if (!mounted) return;
    cubit.restart();
    setState(() {
      _paused = false;
      _counted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = SudokuColors.of(context);
    // Leave room for the top bar, hint, tray and the extra drop zone below
    // the board so short screens don't overflow.
    final boardSide =
        ((MediaQuery.sizeOf(context).height -
                    MediaQuery.paddingOf(context).vertical -
                    230) /
                1.28)
            .clamp(120.0, 420.0);

    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<BlockPuzzleCubit, BlockPuzzleState>(
          listenWhen: (_, current) => !_counted && current.score > 0,
          listener: (context, _) {
            _counted = true;
            context.read<PremiumCubit>().registerPlaceGameStarted();
          },
          builder: (context, state) {
            return Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    children: [
                      _TopBar(
                        l10n: l10n,
                        state: state,
                        onPause: () => setState(() => _paused = true),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.blockPuzzleHint,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.givenDigit.withValues(alpha: 0.6),
                        ),
                      ),
                      const Spacer(),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final side = min(constraints.maxWidth, boardSide);
                          return Center(
                            // The piece floats above the finger, so reaching the
                            // bottom row means the finger is below the board.
                            // Extend the drop zone downwards to allow that.
                            child: SizedBox(
                              width: side,
                              height: side + _dropZoneExtra,
                              child: DragTarget<int>(
                                onWillAcceptWithDetails: (_) => true,
                                onMove: (details) => _updateHover(
                                  details.data,
                                  details.offset,
                                  side / BlockBoard.size,
                                ),
                                onLeave: (_) => _hover.value = null,
                                onAcceptWithDetails: (details) => _drop(
                                  details.data,
                                  details.offset,
                                  side / BlockBoard.size,
                                ),
                                builder: (context, _, _) => Align(
                                  alignment: Alignment.topCenter,
                                  child: SizedBox(
                                    width: side,
                                    height: side,
                                    child: ValueListenableBuilder<_Hover?>(
                                      valueListenable: _hover,
                                      builder: (context, hover, _) =>
                                          CustomPaint(
                                            key: _boardKey,
                                            painter: _BoardPainter(
                                              board: state.board,
                                              hover: hover,
                                              colors: colors,
                                            ),
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const Spacer(),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final side = min(constraints.maxWidth, boardSide);
                          final boardCell = side / BlockBoard.size;
                          return SizedBox(
                            width: side,
                            child: Row(
                              children: [
                                for (var i = 0; i < state.tray.length; i++)
                                  Expanded(
                                    child: _TraySlot(
                                      piece: state.tray[i],
                                      slot: i,
                                      boardCell: boardCell,
                                      playable:
                                          state.tray[i] != null &&
                                          state.board.canPlaceAnywhere(
                                            state.tray[i]!,
                                          ),
                                      onDragEnd: () => _hover.value = null,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
                if (state.isGameOver)
                  _GameOverOverlay(
                    l10n: l10n,
                    state: state,
                    onPlayAgain: _restart,
                  ),
                if (_paused && !state.isGameOver)
                  PauseMenu(
                    onResume: () => setState(() => _paused = false),
                    onRestart: _restart,
                    onExit: () => Navigator.of(context).maybePop(),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.l10n,
    required this.state,
    required this.onPause,
  });

  final AppLocalizations l10n;
  final BlockPuzzleState state;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final colors = SudokuColors.of(context);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark
        ? colors.givenDigit.withValues(alpha: 0.55)
        : colors.givenDigit.withValues(alpha: 0.95);
    final valueColor = isDark ? AppColors.primary : const Color(0xFF3446C9);

    Widget stat(String label, int value) => Column(
      children: [
        Text(
          label.toLowerCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: labelColor,
          ),
        ),
        Text(
          '$value',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            l10n.blockPuzzleTitle,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
              color: AppColors.primary,
            ),
          ),
        ),
        stat(l10n.blockPuzzleScore, state.score),
        const SizedBox(width: 20),
        stat(l10n.blockPuzzleBest, state.bestScore),
        const SizedBox(width: 10),
        Transform.translate(
          offset: const Offset(0, 1),
          child: Material(
            color: colors.headerChip,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onPause,
              child: const SizedBox(
                width: 40,
                height: 36,
                child: Icon(
                  Icons.pause_rounded,
                  size: 24,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TraySlot extends StatelessWidget {
  const _TraySlot({
    required this.piece,
    required this.slot,
    required this.boardCell,
    required this.playable,
    required this.onDragEnd,
  });

  final BlockPiece? piece;
  final int slot;
  final double boardCell;
  final bool playable;
  final VoidCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    final trayCell = boardCell * 0.5;
    final p = piece;

    return SizedBox(
      height: trayCell * 5 + 16,
      child: p == null
          ? null
          : Center(
              child: Draggable<int>(
                data: slot,
                maxSimultaneousDrags: playable ? 1 : 0,
                dragAnchorStrategy: (draggable, context, position) =>
                    Offset(p.width * boardCell / 2, p.height * boardCell + 56),
                onDragEnd: (_) => onDragEnd(),
                onDraggableCanceled: (_, _) => onDragEnd(),
                feedback: Material(
                  type: MaterialType.transparency,
                  child: _PieceView(piece: p, cell: boardCell),
                ),
                childWhenDragging: Opacity(
                  opacity: 0.2,
                  child: _PieceView(piece: p, cell: trayCell),
                ),
                child: Opacity(
                  opacity: playable ? 1 : 0.35,
                  child: _PieceView(piece: p, cell: trayCell),
                ),
              ),
            ),
    );
  }
}

class _PieceView extends StatelessWidget {
  const _PieceView({required this.piece, required this.cell});

  final BlockPiece piece;
  final double cell;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(piece.width * cell, piece.height * cell),
      painter: _PiecePainter(piece, cell),
    );
  }
}

class _PiecePainter extends CustomPainter {
  _PiecePainter(this.piece, this.cell);

  final BlockPiece piece;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final color = blockColors[piece.colorIndex];
    for (final c in piece.cells) {
      paintBlock(
        canvas,
        Rect.fromLTWH(c.col * cell, c.row * cell, cell, cell),
        color,
      );
    }
  }

  @override
  bool shouldRepaint(_PiecePainter old) =>
      old.piece != piece || old.cell != cell;
}

class _BoardPainter extends CustomPainter {
  _BoardPainter({
    required this.board,
    required this.hover,
    required this.colors,
  });

  final BlockBoard board;
  final _Hover? hover;
  final SudokuColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / BlockBoard.size;
    final frame = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(12),
    );

    canvas.save();
    canvas.clipRRect(frame);
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.cellFill);

    // Alternate 3x3 boxes slightly so the Sudoku regions read at a glance.
    for (var br = 0; br < 3; br++) {
      for (var bc = 0; bc < 3; bc++) {
        if ((br + bc).isOdd) {
          canvas.drawRect(
            Rect.fromLTWH(bc * cell * 3, br * cell * 3, cell * 3, cell * 3),
            Paint()..color = colors.cellPeer.withValues(alpha: 0.6),
          );
        }
      }
    }

    final thin = Paint()
      ..color = colors.gridThin
      ..strokeWidth = 1;
    final thick = Paint()
      ..color = colors.gridThick
      ..strokeWidth = 2;
    for (var i = 1; i < BlockBoard.size; i++) {
      final p = i * cell;
      final paint = i % 3 == 0 ? thick : thin;
      canvas.drawLine(Offset(p, 0), Offset(p, size.height), paint);
      canvas.drawLine(Offset(0, p), Offset(size.width, p), paint);
    }

    final h = hover;
    for (var r = 0; r < BlockBoard.size; r++) {
      for (var c = 0; c < BlockBoard.size; c++) {
        final v = board.at(r, c);
        if (v == 0) continue;
        var color = blockColors[v - 1];
        if (h != null && h.clears.contains(r * BlockBoard.size + c)) {
          color = Color.lerp(color, Colors.white, 0.45)!;
        }
        paintBlock(
          canvas,
          Rect.fromLTWH(c * cell, r * cell, cell, cell),
          color,
        );
      }
    }

    if (h != null) {
      final base = h.valid
          ? blockColors[h.piece.colorIndex].withValues(alpha: 0.45)
          : Colors.red.withValues(alpha: 0.25);
      for (final c in h.piece.cells) {
        final r = h.row + c.row;
        final col = h.col + c.col;
        if (r < 0 ||
            r >= BlockBoard.size ||
            col < 0 ||
            col >= BlockBoard.size) {
          continue;
        }
        paintBlock(
          canvas,
          Rect.fromLTWH(col * cell, r * cell, cell, cell),
          base,
        );
      }
    }
    canvas.restore();

    canvas.drawRRect(
      frame.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = colors.gridThick,
    );
  }

  @override
  bool shouldRepaint(_BoardPainter old) =>
      old.board != board || old.hover != hover || old.colors != colors;
}

class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({
    required this.l10n,
    required this.state,
    required this.onPlayAgain,
  });

  final AppLocalizations l10n;
  final BlockPuzzleState state;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final colors = SudokuColors.of(context);

    return Positioned.fill(
      child: ColoredBox(
        color: colors.overlayScrim,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.blockPuzzleGameOverTitle,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${l10n.blockPuzzleScore}: ${state.score}',
                style: TextStyle(fontSize: 18, color: colors.givenDigit),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: onPlayAgain,
                child: Text(l10n.blockPuzzlePlayAgain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
