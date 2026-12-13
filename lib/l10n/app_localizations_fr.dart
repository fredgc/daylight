// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get aboutTitle => 'À propos';

  @override
  String get appTitle => 'Daylight - Heure solaire locale';

  @override
  String get cancelButtonLabel => 'Annuler';

  @override
  String get clockFaceSemantics => 'Cadran solaire Daylight';

  @override
  String get closeButtonLabel => 'Fermer';

  @override
  String get dateTimeHint => 'Date/Heure';

  @override
  String get incrementSpeedHint => 'Vitesse d\'incrémentation';

  @override
  String get invalidCoordinatesError =>
      'Entrez une latitude (-90 à 90) et une longitude (-180 à 180) valides.';

  @override
  String get languageAuto => 'Automatique';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get latitudeLabel => 'Latitude (-90 à 90)';

  @override
  String get locationAutoGps => 'Automatique (GPS)';

  @override
  String get locationFilterHint => 'Filtrer les villes';

  @override
  String get locationHint => 'Emplacement';

  @override
  String get locationManualCoordinates => 'Coordonnées manuelles';

  @override
  String get longitudeLabel => 'Longitude (-180 à 180)';

  @override
  String get privacyPolicyTitle => 'Politique de confidentialité';

  @override
  String get saveButtonLabel => 'Enregistrer';

  @override
  String get selectLocationTitle => 'Choisir l\'emplacement';

  @override
  String get selectLocationTooltip => 'Choisir l\'emplacement';

  @override
  String get switchLanguageTooltip => 'Changer de langue';

  @override
  String get switchThemeTooltip => 'Changer de thème';

  @override
  String get termsOfServiceTitle => 'Conditions d\'utilisation';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeSystem => 'Système';

  @override
  String get transportTooltip => 'Transporter';

  @override
  String get unknownLocation => 'Emplacement inconnu';

  @override
  String get viewPrivacyPolicyTooltip =>
      'Afficher la politique de confidentialité';

  @override
  String get viewTermsTooltip => 'Afficher les conditions d\'utilisation';
}
