import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'SudoBlock'**
  String get appTitle;

  /// No description provided for @blockPuzzleTitle.
  ///
  /// In en, this message translates to:
  /// **'SudoBlock'**
  String get blockPuzzleTitle;

  /// No description provided for @blockPuzzleScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get blockPuzzleScore;

  /// No description provided for @blockPuzzleBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get blockPuzzleBest;

  /// No description provided for @blockPuzzleGameOverTitle.
  ///
  /// In en, this message translates to:
  /// **'No moves left'**
  String get blockPuzzleGameOverTitle;

  /// No description provided for @blockPuzzlePlayAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get blockPuzzlePlayAgain;

  /// No description provided for @blockPuzzleHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the blocks onto the grid. Fill a row, a column or a 3×3 box to clear it.'**
  String get blockPuzzleHint;

  /// No description provided for @modePlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Place blocks'**
  String get modePlaceTitle;

  /// No description provided for @modePlaceDescription.
  ///
  /// In en, this message translates to:
  /// **'Drag blocks onto the grid. Fill rows, columns or 3×3 boxes.'**
  String get modePlaceDescription;

  /// No description provided for @modeFallingTitle.
  ///
  /// In en, this message translates to:
  /// **'Falling blocks'**
  String get modeFallingTitle;

  /// No description provided for @modeFallingDescription.
  ///
  /// In en, this message translates to:
  /// **'Blocks fall into a 9-wide well. Complete rows or 3×3 boxes to clear them.'**
  String get modeFallingDescription;

  /// No description provided for @fallingTitle.
  ///
  /// In en, this message translates to:
  /// **'Falling Blocks'**
  String get fallingTitle;

  /// No description provided for @fallingLines.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get fallingLines;

  /// No description provided for @fallingLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get fallingLevel;

  /// No description provided for @fallingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get fallingNext;

  /// No description provided for @fallingHint.
  ///
  /// In en, this message translates to:
  /// **'Drag sideways to move, tap to rotate, swipe down to drop.'**
  String get fallingHint;

  /// No description provided for @fallingPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get fallingPaused;

  /// No description provided for @fallingResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get fallingResume;

  /// No description provided for @fallingRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart game'**
  String get fallingRestart;

  /// No description provided for @fallingExit.
  ///
  /// In en, this message translates to:
  /// **'Leave game'**
  String get fallingExit;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageTurkish.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get languageTurkish;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get settingsDarkMode;

  /// No description provided for @settingsRules.
  ///
  /// In en, this message translates to:
  /// **'Game rules'**
  String get settingsRules;

  /// No description provided for @rulesClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get rulesClose;

  /// No description provided for @rulesBody.
  ///
  /// In en, this message translates to:
  /// **'Place blocks\n• Drag the three pieces onto the 9×9 grid.\n• Fill a full row, column or 3×3 box to clear it.\n• Clearing several at once scores more.\n• The game ends when none of the pieces fits.\n\nFalling blocks\n• Blocks fall into a 9-wide well. Move them sideways, rotate them, and hold the down button to speed up.\n• Complete a full row or a full 3×3 box to clear it; then every column drops on its own, so chains can follow.\n• Every 8 clears the level goes up and blocks fall faster.\n• The game ends when a new block no longer fits.\n• Use the pause button to resume, restart or leave.'**
  String get rulesBody;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'SudoBlock Premium'**
  String get premiumTitle;

  /// No description provided for @premiumFeatureFalling.
  ///
  /// In en, this message translates to:
  /// **'Falling blocks mode'**
  String get premiumFeatureFalling;

  /// No description provided for @premiumFeaturePlace.
  ///
  /// In en, this message translates to:
  /// **'Unlimited Place blocks games'**
  String get premiumFeaturePlace;

  /// No description provided for @premiumFeatureOnce.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase, no ads'**
  String get premiumFeatureOnce;

  /// No description provided for @premiumBuy.
  ///
  /// In en, this message translates to:
  /// **'Unlock Premium'**
  String get premiumBuy;

  /// No description provided for @premiumRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get premiumRestore;

  /// No description provided for @premiumNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get premiumNotNow;

  /// No description provided for @premiumUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Purchases are not available yet.'**
  String get premiumUnavailable;

  /// No description provided for @premiumRestoreNothing.
  ///
  /// In en, this message translates to:
  /// **'No earlier purchase found.'**
  String get premiumRestoreNothing;

  /// No description provided for @premiumBadge.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumBadge;

  /// No description provided for @premiumFreeLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} free games left'**
  String premiumFreeLeft(int count);

  /// No description provided for @premiumRedeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem code'**
  String get premiumRedeem;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
