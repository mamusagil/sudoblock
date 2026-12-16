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

  @override
  String get modePlaceTitle => 'Blok yerleştir';

  @override
  String get modePlaceDescription =>
      'Blokları ızgaraya sürükle. Satırları, sütunları ya da 3×3 kutuları doldur.';

  @override
  String get modeFallingTitle => 'Düşen bloklar';

  @override
  String get modeFallingDescription =>
      'Bloklar 9 sütunluk kuyuya düşer. Satırları tamamlayarak sil.';

  @override
  String get fallingTitle => 'Düşen Bloklar';

  @override
  String get fallingLines => 'Satır';

  @override
  String get fallingLevel => 'Seviye';

  @override
  String get fallingNext => 'Sonraki';

  @override
  String get fallingHint =>
      'Yana sürükle, döndürmek için dokun, düşürmek için aşağı kaydır.';
}
