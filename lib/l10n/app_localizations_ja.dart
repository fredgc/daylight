// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get aboutTitle => 'このアプリについて';

  @override
  String get appTitle => 'Daylight 太陽時時計';

  @override
  String get cancelButtonLabel => 'キャンセル';

  @override
  String get clockFaceSemantics => 'Daylight 太陽時計の文字盤';

  @override
  String get closeButtonLabel => '閉じる';

  @override
  String get dateTimeHint => '日付/時刻';

  @override
  String get incrementSpeedHint => '速度増加';

  @override
  String get invalidCoordinatesError => '有効な緯度（-90〜90）と経度（-180〜180）を入力してください。';

  @override
  String get languageAuto => '自動';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get latitudeLabel => '緯度（-90〜90）';

  @override
  String get locationAutoGps => '自動（GPS）';

  @override
  String get locationFilterHint => '都市を絞り込む';

  @override
  String get locationHint => '位置';

  @override
  String get locationManualCoordinates => '手動で座標を入力';

  @override
  String get longitudeLabel => '経度（-180〜180）';

  @override
  String get privacyPolicyTitle => 'プライバシーポリシー';

  @override
  String get saveButtonLabel => '保存';

  @override
  String get selectLocationTitle => '位置を選択';

  @override
  String get selectLocationTooltip => '位置を選択';

  @override
  String get switchLanguageTooltip => '言語を切り替える';

  @override
  String get switchThemeTooltip => 'テーマを切り替える';

  @override
  String get termsOfServiceTitle => '利用規約';

  @override
  String get themeDark => 'ダーク';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeSystem => 'システム';

  @override
  String get transportTooltip => 'トランスポート';

  @override
  String get unknownLocation => '不明な位置';

  @override
  String get viewPrivacyPolicyTooltip => 'プライバシーポリシーを表示';

  @override
  String get viewTermsTooltip => '利用規約を表示';
}
