// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get aboutTitle => '关于';

  @override
  String get appTitle => 'Daylight 本地太阳时';

  @override
  String get cancelButtonLabel => '取消';

  @override
  String get clockFaceSemantics => 'Daylight 太阳表盘';

  @override
  String get closeButtonLabel => '关闭';

  @override
  String get dateTimeHint => '日期/时间';

  @override
  String get incrementSpeedHint => '递增速度';

  @override
  String get invalidCoordinatesError => '请输入有效的纬度（-90 至 90）和经度（-180 至 180）。';

  @override
  String get languageAuto => '自动';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get latitudeLabel => '纬度（-90 至 90）';

  @override
  String get locationAutoGps => '自动（GPS）';

  @override
  String get locationFilterHint => '筛选城市';

  @override
  String get locationHint => '位置';

  @override
  String get locationManualCoordinates => '手动输入坐标';

  @override
  String get longitudeLabel => '经度（-180 至 180）';

  @override
  String get privacyPolicyTitle => '隐私政策';

  @override
  String get saveButtonLabel => '保存';

  @override
  String get selectLocationTitle => '选择位置';

  @override
  String get selectLocationTooltip => '选择位置';

  @override
  String get switchLanguageTooltip => '切换语言';

  @override
  String get switchThemeTooltip => '切换主题';

  @override
  String get termsOfServiceTitle => '服务条款';

  @override
  String get themeDark => '深色';

  @override
  String get themeLight => '浅色';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get transportTooltip => '传输';

  @override
  String get unknownLocation => '未知位置';

  @override
  String get viewPrivacyPolicyTooltip => '查看隐私政策';

  @override
  String get viewTermsTooltip => '查看服务条款';
}
