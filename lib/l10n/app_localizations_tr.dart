// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'SudoBlock';

  @override
  String get blockPuzzleTitle => 'SudoBlock';

  @override
  String get blockPuzzleScore => 'Skor';

  @override
  String get blockPuzzleBest => 'En iyi';

  @override
  String get blockPuzzleGameOverTitle => 'Hamle kalmadı';

  @override
  String get blockPuzzlePlayAgain => 'Tekrar oyna';

  @override
  String get blockPuzzleHint =>
      'Blokları ızgaraya sürükle. Bir satırı, sütunu ya da 3×3 kutuyu doldurunca silinir.';
}
