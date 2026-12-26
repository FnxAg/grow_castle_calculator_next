import 'package:intl/intl.dart';

/// 英文缩写单位的显示风格
enum CompactEnglishStyle {
  /// 标准
  standard,

  /// 游戏内
  game,
}

/// 一个数量级缩写档位
class CompactUnit {
  const CompactUnit(this.threshold, this.suffix);

  final double threshold;
  final String suffix;
}

/// 语言对应的缩写单位体系（阈值从大到小）
enum CompactUnitSystem {
  english([
    CompactUnit(1e18, 'E'),
    CompactUnit(1e15, 'P'),
    CompactUnit(1e12, 'T'),
    CompactUnit(1e9, 'B'),
    CompactUnit(1e6, 'M'),
    CompactUnit(1e3, 'K'),
  ]),
  simplifiedChinese([
    CompactUnit(1e16, '亿亿'),
    CompactUnit(1e12, '万亿'),
    CompactUnit(1e8, '亿'),
    CompactUnit(1e4, '万'),
  ]),
  traditionalChinese([
    CompactUnit(1e16, '億億'),
    CompactUnit(1e12, '萬億'),
    CompactUnit(1e8, '億'),
    CompactUnit(1e4, '萬'),
  ]);

  const CompactUnitSystem(this.units);

  final List<CompactUnit> units;
}

/// 紧凑数字格式化：单位体系、语言与小数位各自独立配置
class CompactNumberFormat {
  const CompactNumberFormat(
    this.units, {
    this.locale = 'en',
    this.fractionDigits = 2,
    this.trimTrailingZeros = true,
    this.englishStyle = CompactEnglishStyle.standard,
  });

  final CompactUnitSystem units;
  final String locale;

  /// 最多保留的小数位数
  final int fractionDigits;

  /// 是否舍去小数末尾的 0
  final bool trimTrailingZeros;
  final CompactEnglishStyle englishStyle;

  static final Map<String, NumberFormat> _decimalFormats = {};
  static final Map<String, NumberFormat> _integerFormats = {};

  NumberFormat get _decimal {
    final minDigits = trimTrailingZeros ? 0 : fractionDigits;
    return _decimalFormats.putIfAbsent(
      '$locale|$fractionDigits|$minDigits',
      () => NumberFormat.decimalPattern(locale)
        ..minimumFractionDigits = minDigits
        ..maximumFractionDigits = fractionDigits,
    );
  }

  NumberFormat get _integer => _integerFormats.putIfAbsent(
    '$locale|0',
    () => NumberFormat.decimalPattern(locale)
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = 0,
  );

  String format(num value) {
    if (value.isNaN || value.isInfinite) return value.toString();
    final negative = value < 0;
    final absolute = value.abs().toDouble();
    final gameStyle =
        units == CompactUnitSystem.english &&
        englishStyle == CompactEnglishStyle.game;
    final unitList = units.units;
    for (var i = 0; i < unitList.length; i++) {
      final unit = unitList[i];
      if (absolute < unit.threshold) continue;
      if (gameStyle) {
        // 游戏内英文风格：单位降一档并向下取整；不足 1M 时直接显示整数
        final lower = i + 1 < unitList.length
            ? unitList[i + 1]
            : const CompactUnit(1, '');
        final scaled = absolute / lower.threshold;
        return _signed(
          negative,
          '${_integer.format(scaled.truncate())}${lower.suffix}',
        );
      }
      final scaled = absolute / unit.threshold;
      return _signed(negative, '${_decimal.format(scaled)}${unit.suffix}');
    }
    final text = gameStyle
        ? _integer.format(absolute.truncate())
        : _integer.format(absolute.round());
    return _signed(negative, text);
  }

  String _signed(bool negative, String text) => negative ? '-$text' : text;
}
