import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/sudoku_colors.dart';
import '../../../../core/widgets/block_painting.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/falling_board.dart';
import '../../domain/falling_piece.dart';
import '../cubit/falling_cubit.dart';
import '../cubit/falling_state.dart';

class FallingPage extends StatelessWidget {
  const FallingPage({super.key, this.cubit});

  /// Optional pre-built cubit (used by tests).
  final FallingCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final existing = cubit;
    if (existing != null) {
      return BlocProvider.value(value: existing, child: const _FallingView());
    }
    return BlocProvider(
      create: (_) => FallingCubit(),
      child: const _FallingView(),
    );
  }
}

class _FallingView extends StatefulWidget {
  const _FallingView();

  @override
  State<_FallingView> createState() => _FallingViewState();
}

class _FallingViewState extends State<_FallingView>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      context.read<FallingCubit>().pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<FallingCubit, FallingState>(
          builder: (context, state) {
            return Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                    children: [
                      _TopBar(l10n: l10n, state: state),
                      const SizedBox(height: 8),
                      Expanded(
                        child: _Playfield(state: state, l10n: l10n),
                      ),
                      const SizedBox(height: 8),
                      const _Controls(),
                    ],
                  ),
                ),
                if (state.isPaused && !state.isGameOver)
                  _PausedOverlay(l10n: l10n),
                if (state.isGameOver)
                  _GameOverOverlay(l10n: l10n, state: state),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.l10n, required this.state});

  final AppLocalizations l10n;
  final FallingState state;

  @override
  Widget build(BuildContext context) {
    final colors = SudokuColors.of(context);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark
        ? colors.givenDigit.withValues(alpha: 0.55)
        : colors.givenDigit.withValues(alpha: 0.95);
    final valueColor = isDark ? AppColors.primary : const Color(0xFF3446C9);

    Widget stat(String label, int value) => Padding(
      padding: const EdgeInsets.only(left: 14),
      child: Column(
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
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            l10n.fallingTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
              color: AppColors.primary,
            ),
          ),
        ),
        stat(l10n.blockPuzzleScore, state.score),
        stat(l10n.fallingLines, state.lines),
        stat(l10n.fallingLevel, state.level),
        const SizedBox(width: 8),
      ],
    );
  }
}

class _Playfield extends StatefulWidget {
  const _Playfield({required this.state, required this.l10n});

  final FallingState state;
  final AppLocalizations l10n;

  @override
  State<_Playfield> createState() => _PlayfieldState();
}

class _PlayfieldState extends State<_Playfield> {
  double _dragCarry = 0;
  double _dragCarryY = 0;

  @override
  Widget build(BuildContext context) {
    final colors = SudokuColors.of(context);
    final cubit = context.read<FallingCubit>();
    final state = widget.state;

    return LayoutBuilder(
      builder: (context, constraints) {
        const nextWidth = 84.0;
        const gap = 12.0;
        final cell = min(
          (constraints.maxWidth - nextWidth - gap) / FallingBoard.cols,
          constraints.maxHeight / FallingBoard.rows,
        );
        final boardW = cell * FallingBoard.cols;
        final boardH = cell * FallingBoard.rows;

        return Center(
          child: SizedBox(
            width: boardW + gap + nextWidth,
            height: boardH,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: cubit.rotate,
                  onHorizontalDragStart: (_) => _dragCarry = 0,
                  onHorizontalDragUpdate: (d) {
                    _dragCarry += d.delta.dx;
                    while (_dragCarry >= cell) {
                      cubit.moveRight();
                      _dragCarry -= cell;
                    }
                    while (_dragCarry <= -cell) {
                      cubit.moveLeft();
                      _dragCarry += cell;
                    }
                  },
                  onVerticalDragStart: (_) => _dragCarryY = 0,
                  onVerticalDragUpdate: (d) {
                    _dragCarryY += d.delta.dy;
                    while (_dragCarryY >= cell) {
                      cubit.softDrop();
                      _dragCarryY -= cell;
                    }
                    if (_dragCarryY < 0) _dragCarryY = 0;
                  },
                  child: CustomPaint(
                    size: Size(boardW, boardH),
                    painter: _WellPainter(
                      board: state.board,
                      piece: state.current,
                      colors: colors,
                    ),
                  ),
                ),
                const SizedBox(width: gap),
                SizedBox(
                  width: nextWidth,
                  child: Column(
                    children: [
                      Text(
                        widget.l10n.fallingNext.toLowerCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? colors.givenDigit.withValues(alpha: 0.55)
                              : colors.givenDigit.withValues(alpha: 0.95),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: nextWidth,
                        height: nextWidth,
                        decoration: BoxDecoration(
                          color: colors.cellFill,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: colors.gridThin),
                        ),
                        child: CustomPaint(painter: _NextPainter(state.next)),
                      ),
                      const SizedBox(height: 12),
                      Material(
                        color: colors.headerChip,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: context.read<FallingCubit>().pause,
                          child: SizedBox(
                            width: nextWidth,
                            height: 48,
                            child: const Icon(
                              Icons.pause_rounded,
                              size: 26,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WellPainter extends CustomPainter {
  _WellPainter({
    required this.board,
    required this.piece,
    required this.colors,
  });

  final FallingBoard board;
  final ActivePiece? piece;
  final SudokuColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / FallingBoard.cols;
    final frame = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(12),
    );

    canvas.save();
    canvas.clipRRect(frame);
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.cellFill);

    // Shade alternate 3x3 boxes, since boxes clear like rows do.
    const box = FallingBoard.boxSize;
    for (var br = 0; br < FallingBoard.rows ~/ box; br++) {
      for (var bc = 0; bc < FallingBoard.cols ~/ box; bc++) {
        if ((br + bc).isOdd) {
          canvas.drawRect(
            Rect.fromLTWH(
              bc * box * cell,
              br * box * cell,
              box * cell,
              box * cell,
            ),
            Paint()..color = colors.cellPeer.withValues(alpha: 0.28),
          );
        }
      }
    }
    final thin = Paint()
      ..color = colors.gridThin
      ..strokeWidth = 1;
    for (var c = 1; c < FallingBoard.cols; c++) {
      canvas.drawLine(Offset(c * cell, 0), Offset(c * cell, size.height), thin);
    }
    for (var r = 1; r < FallingBoard.rows; r++) {
      canvas.drawLine(Offset(0, r * cell), Offset(size.width, r * cell), thin);
    }

    for (var r = 0; r < FallingBoard.rows; r++) {
      for (var c = 0; c < FallingBoard.cols; c++) {
        final v = board.at(r, c);
        if (v == 0) continue;
        paintBlock(
          canvas,
          Rect.fromLTWH(c * cell, r * cell, cell, cell),
          blockColors[v - 1],
        );
      }
    }

    final p = piece;
    if (p != null) {
      final color = blockColors[p.colorIndex];
      for (final c in p.cells) {
        paintBlock(
          canvas,
          Rect.fromLTWH(
            (p.col + c.col) * cell,
            (p.row + c.row) * cell,
            cell,
            cell,
          ),
          color,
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
  bool shouldRepaint(_WellPainter old) =>
      old.board != board || old.piece != piece || old.colors != colors;
}

class _NextPainter extends CustomPainter {
  _NextPainter(this.shape);

  final FallingShape shape;

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 14.0;
    final w = shape.cells.map((c) => c.col).reduce(max) + 1;
    final h = shape.cells.map((c) => c.row).reduce(max) + 1;
    final dx = (size.width - w * cell) / 2;
    final dy = (size.height - h * cell) / 2;
    for (final c in shape.cells) {
      paintBlock(
        canvas,
        Rect.fromLTWH(dx + c.col * cell, dy + c.row * cell, cell, cell),
        blockColors[shape.colorIndex],
      );
    }
  }

  @override
  bool shouldRepaint(_NextPainter old) => old.shape != shape;
}

class _Controls extends StatelessWidget {
  const _Controls();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FallingCubit>();

    Widget button(
      IconData icon,
      VoidCallback onTap, {
      bool primary = false,
      double iconSize = 34,
    }) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Material(
            color: primary
                ? AppColors.primary
                : SudokuColors.of(context).headerChip,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onTap,
              child: SizedBox(
                height: 52,
                child: Icon(
                  icon,
                  size: iconSize,
                  color: primary ? Colors.white : AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        button(Icons.arrow_left, cubit.moveLeft, iconSize: 46),
        button(Icons.rotate_right, cubit.rotate),
        button(Icons.arrow_right, cubit.moveRight, iconSize: 46),
        const Expanded(child: _FastFallButton()),
      ],
    );
  }
}

/// Speeds up the fall while it is held down; releasing returns to normal.
class _FastFallButton extends StatefulWidget {
  const _FastFallButton();

  @override
  State<_FastFallButton> createState() => _FastFallButtonState();
}

class _FastFallButtonState extends State<_FastFallButton> {
  Timer? _timer;
  bool _pressed = false;

  void _start() {
    final cubit = context.read<FallingCubit>();
    setState(() => _pressed = true);
    cubit.softDrop();
    _timer?.cancel();
    _timer = Timer.periodic(
      const Duration(milliseconds: 60),
      (_) => cubit.softDrop(),
    );
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    if (mounted) setState(() => _pressed = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Listener(
        onPointerDown: (_) => _start(),
        onPointerUp: (_) => _stop(),
        onPointerCancel: (_) => _stop(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          height: 52,
          decoration: BoxDecoration(
            color: _pressed
                ? AppColors.primary.withValues(alpha: 0.75)
                : AppColors.primary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 44,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _PausedOverlay extends StatelessWidget {
  const _PausedOverlay({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = SudokuColors.of(context);
    final cubit = context.read<FallingCubit>();

    return Positioned.fill(
      child: ColoredBox(
        color: colors.overlayScrim,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _MenuButton(
                    label: l10n.fallingResume,
                    onPressed: cubit.resume,
                    filled: true,
                  ),
                  const SizedBox(height: 12),
                  _MenuButton(
                    label: l10n.fallingRestart,
                    onPressed: cubit.restart,
                  ),
                  const SizedBox(height: 12),
                  _MenuButton(
                    label: l10n.fallingExit,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
    );
    const textStyle = TextStyle(fontSize: 20, fontWeight: FontWeight.w500);

    return SizedBox(
      height: 64,
      child: filled
          ? FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: shape,
                textStyle: textStyle,
              ),
              child: Text(label),
            )
          : OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: shape,
                textStyle: textStyle,
              ),
              child: Text(label),
            ),
    );
  }
}

class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({required this.l10n, required this.state});

  final AppLocalizations l10n;
  final FallingState state;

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
                onPressed: context.read<FallingCubit>().restart,
                child: Text(l10n.blockPuzzlePlayAgain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
