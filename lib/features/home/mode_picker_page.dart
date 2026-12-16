import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/sudoku_colors.dart';
import '../../l10n/app_localizations.dart';
import '../block_puzzle/presentation/pages/block_puzzle_page.dart';
import '../falling_blocks/presentation/pages/falling_page.dart';
import '../settings/settings_sheet.dart';

class ModePickerPage extends StatelessWidget {
  const ModePickerPage({super.key});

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
              _ModeCard(
                icon: Icons.grid_view_rounded,
                title: l10n.modePlaceTitle,
                description: l10n.modePlaceDescription,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const BlockPuzzlePage(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _ModeCard(
                icon: Icons.south_rounded,
                title: l10n.modeFallingTitle,
                description: l10n.modeFallingDescription,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const FallingPage()),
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
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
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
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(icon, size: 36, color: AppColors.primary),
              const SizedBox(width: 16),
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
