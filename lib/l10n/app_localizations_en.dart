// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SudoBlock';

  @override
  String get blockPuzzleTitle => 'SudoBlock';

  @override
  String get blockPuzzleScore => 'Score';

  @override
  String get blockPuzzleBest => 'Best';

  @override
  String get blockPuzzleGameOverTitle => 'No moves left';

  @override
  String get blockPuzzlePlayAgain => 'Play again';

  @override
  String get blockPuzzleHint =>
      'Drag the blocks onto the grid. Fill a row, a column or a 3×3 box to clear it.';

  @override
  String get modePlaceTitle => 'Place blocks';

  @override
  String get modePlaceDescription =>
      'Drag blocks onto the grid. Fill rows, columns or 3×3 boxes.';

  @override
  String get modeFallingTitle => 'Falling blocks';

  @override
  String get modeFallingDescription =>
      'Blocks fall into a 9-wide well. Complete rows or 3×3 boxes to clear them.';

  @override
  String get fallingTitle => 'Falling Blocks';

  @override
  String get fallingLines => 'Lines';

  @override
  String get fallingLevel => 'Level';

  @override
  String get fallingNext => 'Next';

  @override
  String get fallingHint =>
      'Drag sideways to move, tap to rotate, swipe down to drop.';

  @override
  String get fallingPaused => 'Paused';

  @override
  String get fallingResume => 'Resume';

  @override
  String get fallingRestart => 'Restart game';

  @override
  String get fallingExit => 'Leave game';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsDarkMode => 'Dark mode';

  @override
  String get settingsRules => 'Game rules';

  @override
  String get rulesClose => 'Close';

  @override
  String get rulesBody =>
      'Place blocks\n• Drag the three pieces onto the 9×9 grid.\n• Fill a full row, column or 3×3 box to clear it.\n• Clearing several at once scores more.\n• The game ends when none of the pieces fits.\n\nFalling blocks\n• Blocks fall into a 9-wide well. Move them sideways, rotate them, and hold the down button to speed up.\n• Complete a full row or a full 3×3 box to clear it; then every column drops on its own, so chains can follow.\n• Every 8 clears the level goes up and blocks fall faster.\n• The game ends when a new block no longer fits.\n• Use the pause button to resume, restart or leave.';

  @override
  String get premiumTitle => 'SudoBlock Premium';

  @override
  String get premiumFeatureFalling => 'Falling blocks mode';

  @override
  String get premiumFeaturePlace => 'Unlimited Place blocks games';

  @override
  String get premiumFeatureOnce => 'One-time purchase, no ads';

  @override
  String get premiumBuy => 'Unlock Premium';

  @override
  String get premiumRestore => 'Restore purchases';

  @override
  String get premiumNotNow => 'Not now';

  @override
  String get premiumUnavailable => 'Purchases are not available yet.';

  @override
  String get premiumRestoreNothing => 'No earlier purchase found.';

  @override
  String get premiumBadge => 'Premium';

  @override
  String premiumFreeLeft(int count) {
    return '$count free games left';
  }

  @override
  String get premiumRedeem => 'Redeem code';
}
