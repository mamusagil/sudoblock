import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/premium/premium_cubit.dart';
import '../../core/premium/premium_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/sudoku_colors.dart';
import '../../core/widgets/block_painting.dart';
import '../../l10n/app_localizations.dart';
import '../block_puzzle/presentation/pages/block_puzzle_page.dart';
import '../falling_blocks/presentation/pages/falling_page.dart';
import '../premium/paywall_page.dart';
import '../settings/settings_sheet.dart';

class ModePickerPage extends StatelessWidget {
  const ModePickerPage({super.key});

  /// Opens [page], showing the paywall first when the mode is locked.
  Future<void> _open(
    BuildContext context, {
    required bool allowed,
    required Widget page,
  }) async {
    final navigator = Navigator.of(context);
    var ok = allowed;
    if (!ok) ok = await showPaywall(context);
    if (!ok) return;
    await navigator.push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.appTitle,
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.5,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.settingsTitle,
                    onPressed: () => showSettingsSheet(context),
                    icon: const Icon(
                      Icons.settings_outlined,
                      size: 28,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              BlocBuilder<PremiumCubit, PremiumState>(
                builder: (context, premium) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ModeCard(
                      preview: const _PlacePreview(),
                      title: l10n.modePlaceTitle,
                      description: l10n.modePlaceDescription,
                      note: placeCardNote(l10n, premium),
                      locked: !premium.canStartPlaceGame,
                      onTap: () => _open(
                        context,
                        allowed: premium.canStartPlaceGame,
                        page: const BlockPuzzlePage(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _ModeCard(
                      preview: const _FallingPreview(),
                      title: l10n.modeFallingTitle,
                      description: l10n.modeFallingDescription,
                      note: premium.isPremium ? null : l10n.premiumBadge,
                      locked: !premium.canPlayFalling,
                      onTap: () => _open(
                        context,
                        allowed: premium.canPlayFalling,
                        page: const FallingPage(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.preview,
    required this.title,
    required this.description,
    required this.onTap,
    this.note,
    this.locked = false,
  });

  final String? note;
  final bool locked;
  final Widget preview;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = SudokuColors.of(context);

    return Material(
      color: colors.headerChip,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Row(
            children: [
              preview,
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.givenDigit.withValues(alpha: 0.65),
                      ),
                    ),
                    if (note != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (locked)
                            const Padding(
                              padding: EdgeInsets.only(right: 4),
                              child: Icon(
                                Icons.lock_rounded,
                                size: 14,
                                color: AppColors.primary,
                              ),
                            ),
                          Text(
                            note!,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const double _previewSize = 84;

class _PlacePreview extends StatelessWidget {
  const _PlacePreview();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      size: Size(_previewSize, _previewSize),
      painter: _MiniGridPainter(falling: false),
    );
  }
}

class _FallingPreview extends StatelessWidget {
  const _FallingPreview();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      size: Size(_previewSize + 12, _previewSize * 1.75),
      painter: _MiniGridPainter(falling: true),
    );
  }
}

/// A tiny 3x3 box: filled for the placement mode, with a falling piece for
/// the falling mode.
class _MiniGridPainter extends CustomPainter {
  const _MiniGridPainter({required this.falling});

  final bool falling;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 3;
    Rect at(int row, int col) =>
        Rect.fromLTWH(col * cell, row * cell, cell, cell);

    if (!falling) {
      const palette = [0, 1, 2, 3, 4, 5, 0, 2];
      var i = 0;
      for (var r = 0; r < 3; r++) {
        for (var c = 0; c < 3; c++) {
          if (r == 1 && c == 1) {
            paintBlock(canvas, at(r, c), blockColors[3]);
          } else {
            paintBlock(canvas, at(r, c), blockColors[palette[i++ % 8]]);
          }
        }
      }
      return;
    }

    _paintWell(canvas, size);
  }

  /// A 6x9 well with a stack at the bottom (one 3x3 box outlined), and a
  /// three-cell piece falling in.
  void _paintWell(Canvas canvas, Size size) {
    const cols = 6;
    const rows = 9;
    final cell = (size.height - 8) / rows;
    final left = (size.width - cell * cols) / 2;
    const top = 4.0;
    Rect at(int row, int col) =>
        Rect.fromLTWH(left + col * cell, top + row * cell, cell, cell);

    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = AppColors.primary;
    final x0 = left - 3;
    final x1 = left + cols * cell + 3;
    final yTop = top;
    final yBottom = top + rows * cell + 3;
    canvas.drawPath(
      Path()
        ..moveTo(x0, yTop)
        ..lineTo(x0, yBottom)
        ..lineTo(x1, yBottom)
        ..lineTo(x1, yTop),
      frame,
    );

    const stack = <(int, int, int)>[
      (8, 0, 0),
      (8, 1, 1),
      (8, 2, 2),
      (8, 3, 4),
      (8, 4, 5),
      (8, 5, 3),
      (7, 0, 5),
      (7, 1, 3),
      (7, 3, 0),
      (7, 4, 2),
      (6, 0, 1),
      (6, 4, 4),
    ];
    for (final (r, c, color) in stack) {
      paintBlock(canvas, at(r, c), blockColors[color]);
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top + 6 * cell, 3 * cell, 3 * cell).deflate(0.5),
        const Radius.circular(4),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = AppColors.primary.withValues(alpha: 0.7),
    );

    // Falling piece with a short trail above it.
    final trailX = left + 2.5 * cell;
    final trail = Paint()
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = AppColors.primary.withValues(alpha: 0.6);
    canvas.drawLine(
      Offset(trailX, top + 2),
      Offset(trailX, top + cell * 0.8),
      trail,
    );
    paintBlock(canvas, at(1, 2), blockColors[3]);
    paintBlock(canvas, at(2, 2), blockColors[3]);
    paintBlock(canvas, at(2, 3), blockColors[3]);
  }

  @override
  bool shouldRepaint(covariant _MiniGridPainter old) => old.falling != falling;
}
