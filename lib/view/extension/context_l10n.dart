import 'package:grow_castle_calculator_next/core/format/compact_number.dart';
import 'package:material_ui/material_ui.dart';

/// 当前 locale 的读取扩展。
///
/// 文案本身走 gen-l10n 的 `AppLocalizations`，这里只处理"同一份数据按语言换
/// 写法"的场景（数字单位、日期格式这类），它们不属于词条表。
///
/// 与 [ResponsiveContext] 同理：语言取 `Localizations.localeOf`，即 MaterialApp
/// 解析后的实际语言（含用户在设置里的覆盖），而不是 `PlatformDispatcher.locale`。
extension L10nLocale on BuildContext {
  /// 界面语言是否为中文。
  bool get isChineseLocale => Localizations.localeOf(this).languageCode == 'zh';

  /// 界面语言是否为繁体中文（`zh_Hant`）。
  bool get isTraditionalChineseLocale =>
      Localizations.localeOf(this).scriptCode == 'Hant';

  /// 是否使用英文缩写单位（K/M/B）。
  ///
  /// 非中文界面固定英文；中文界面由设置项决定，默认中文（万/亿）。
  bool get isCompactUnitEnglish =>
      !isChineseLocale || CompactUnitScope.of(this);

  /// 英文缩写单位的显示风格
  CompactEnglishStyle get compactEnglishStyle =>
      CompactEnglishStyleScope.of(this);

  /// 当前界面对应的缩写单位体系
  CompactUnitSystem get compactUnitSystem => isCompactUnitEnglish
      ? CompactUnitSystem.english
      : isTraditionalChineseLocale
      ? CompactUnitSystem.traditionalChinese
      : CompactUnitSystem.simplifiedChinese;

  /// 按当前语言与设置格式化紧凑数字
  String formatCompact(
    num value, {
    int fractionDigits = 2,
    bool trimTrailingZeros = true,
    CompactEnglishStyle? englishStyle,
  }) => CompactNumberFormat(
    compactUnitSystem,
    locale: Localizations.localeOf(this).toString(),
    fractionDigits: fractionDigits,
    trimTrailingZeros: trimTrailingZeros,
    englishStyle: englishStyle ?? compactEnglishStyle,
  ).format(value);
}

/// 把"中文界面下用英文缩写单位"的设置下发给 [L10nLocale.isCompactUnitEnglish]
/// 的读取者；设置变化时依赖它的界面跟着重建。
class CompactUnitScope extends InheritedNotifier<ValueNotifier<bool>> {
  const CompactUnitScope({
    super.key,
    required ValueNotifier<bool> notifier,
    required super.child,
  }) : super(notifier: notifier);

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<CompactUnitScope>()
          ?.notifier
          ?.value ??
      false;
}

/// 把英文缩写风格的设置下发给 `formatCompact` 的调用方；设置变化时相关界面重建。
class CompactEnglishStyleScope
    extends InheritedNotifier<ValueNotifier<CompactEnglishStyle>> {
  const CompactEnglishStyleScope({
    super.key,
    required ValueNotifier<CompactEnglishStyle> notifier,
    required super.child,
  }) : super(notifier: notifier);

  static CompactEnglishStyle of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<CompactEnglishStyleScope>()
          ?.notifier
          ?.value ??
      CompactEnglishStyle.standard;
}
