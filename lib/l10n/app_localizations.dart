import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_lt.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_zh.dart';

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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('lt'),
    Locale('pt'),
    Locale('zh')
  ];

  /// Title for the About dialog and menu item
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// The title of the application displayed in the app bar and window title
  ///
  /// In en, this message translates to:
  /// **'Daylight Local Time'**
  String get appTitle;

  /// Button label to cancel a dialog
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButtonLabel;

  /// Accessibility semantic label for the main analog clock face
  ///
  /// In en, this message translates to:
  /// **'Daylight solar clock face'**
  String get clockFaceSemantics;

  /// Button label to close a dialog
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeButtonLabel;

  /// Placeholder hint text for the debug date/time input field
  ///
  /// In en, this message translates to:
  /// **'Date/Time'**
  String get dateTimeHint;

  /// Placeholder hint text for the debug increment speed input field
  ///
  /// In en, this message translates to:
  /// **'Increment Speed'**
  String get incrementSpeedHint;

  /// Validation error shown when manual latitude or longitude is invalid
  ///
  /// In en, this message translates to:
  /// **'Enter valid latitude (-90 to 90) and longitude (-180 to 180).'**
  String get invalidCoordinatesError;

  /// Label for system default language selection
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get languageAuto;

  /// Label for English language selection
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Label for Spanish language selection
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// Input field label for latitude in degrees
  ///
  /// In en, this message translates to:
  /// **'Latitude (-90 to 90)'**
  String get latitudeLabel;

  /// Option to use automatic GPS/device geolocation
  ///
  /// In en, this message translates to:
  /// **'Automatic (GPS)'**
  String get locationAutoGps;

  /// Placeholder hint for filtering the preset city list
  ///
  /// In en, this message translates to:
  /// **'Filter cities'**
  String get locationFilterHint;

  /// Placeholder hint text for the debug location input field
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationHint;

  /// Option to enter custom latitude and longitude coordinates
  ///
  /// In en, this message translates to:
  /// **'Manual coordinates'**
  String get locationManualCoordinates;

  /// Input field label for longitude in degrees
  ///
  /// In en, this message translates to:
  /// **'Longitude (-180 to 180)'**
  String get longitudeLabel;

  /// Title for the Privacy Policy dialog
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// Button label to save changes in a dialog
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButtonLabel;

  /// Title for the location selection dialog
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get selectLocationTitle;

  /// Accessibility tooltip for the location selector button
  ///
  /// In en, this message translates to:
  /// **'Select location'**
  String get selectLocationTooltip;

  /// Accessibility tooltip for the language selector menu button
  ///
  /// In en, this message translates to:
  /// **'Switch language'**
  String get switchLanguageTooltip;

  /// Accessibility tooltip for the theme mode selector menu button
  ///
  /// In en, this message translates to:
  /// **'Switch theme'**
  String get switchThemeTooltip;

  /// Title for the Terms of Service dialog
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfServiceTitle;

  /// Label for dark theme mode
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Label for light theme mode
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Label for system default theme mode
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Accessibility tooltip for the transport action button
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transportTooltip;

  /// Display text when location coordinates are not available
  ///
  /// In en, this message translates to:
  /// **'Unknown location'**
  String get unknownLocation;

  /// Accessibility tooltip for viewing the privacy policy
  ///
  /// In en, this message translates to:
  /// **'View Privacy Policy'**
  String get viewPrivacyPolicyTooltip;

  /// Accessibility tooltip for viewing the terms of service
  ///
  /// In en, this message translates to:
  /// **'View Terms of Service'**
  String get viewTermsTooltip;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'de',
        'en',
        'es',
        'fr',
        'ja',
        'lt',
        'pt',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'lt':
      return AppLocalizationsLt();
    case 'pt':
      return AppLocalizationsPt();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
