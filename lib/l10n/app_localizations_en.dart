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
}
