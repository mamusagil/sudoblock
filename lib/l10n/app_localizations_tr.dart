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
      'Bloklar 9 sütunluk kuyuya düşer. Satırları ya da 3×3 kutuları tamamlayarak sil.';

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

  @override
  String get fallingPaused => 'Duraklatıldı';

  @override
  String get fallingResume => 'Devam et';

  @override
  String get fallingRestart => 'Oyunu yeniden başlat';

  @override
  String get fallingExit => 'Oyundan çık';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsDarkMode => 'Koyu tema';

  @override
  String get settingsRules => 'Oyun kuralları';

  @override
  String get rulesClose => 'Kapat';

  @override
  String get rulesBody =>
      'Blokları yerleştir\n• Üç parçayı 9×9 tahtaya sürükle.\n• Dolan satır, sütun ya da 3×3 kutu silinir.\n• Aynı anda birden fazlasını silmek daha çok puan kazandırır.\n• Hiçbir parça sığmayınca oyun biter.\n\nDüşen bloklar\n• Bloklar 9 sütunluk kuyuya düşer. Yana kaydır, döndür, aşağı oka basılı tutarak hızlandır.\n• Dolan satır ya da 3×3 kutu silinir; sonra her sütun kendi başına aşağı iner, böylece zincirleme silmeler olabilir.\n• Her 8 silmede seviye artar ve bloklar daha hızlı düşer.\n• Yeni blok sığmayınca oyun biter.\n• Devam etmek, yeniden başlamak ya da çıkmak için pause tuşunu kullan.';

  @override
  String get premiumTitle => 'SudoBlock Premium';

  @override
  String get premiumFeatureFalling => 'Düşen bloklar modu';

  @override
  String get premiumFeaturePlace => 'Sınırsız Blok yerleştir oyunu';

  @override
  String get premiumFeatureOnce => 'Tek seferlik ödeme, reklam yok';

  @override
  String get premiumBuy => 'Premium\'u aç';

  @override
  String get premiumRestore => 'Satın alımları geri yükle';

  @override
  String get premiumNotNow => 'Şimdi değil';

  @override
  String get premiumUnavailable => 'Satın alma henüz kullanılamıyor.';

  @override
  String get premiumRestoreNothing => 'Önceki bir satın alma bulunamadı.';

  @override
  String get premiumBadge => 'Premium';

  @override
  String premiumFreeLeft(int count) {
    return '$count ücretsiz oyun kaldı';
  }

  @override
  String get premiumRedeem => 'Kodu kullan';
}
