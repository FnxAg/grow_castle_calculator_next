extension IntNumFormat on int {
  /// 千位分隔符格式化
  String format() => _thousands(toString());
}

extension DoubleNumFormat on double {
  String format({int fractionDigits = 2}) {
    if (isNaN || isInfinite) return toString();
    final negative = this < 0;
    final absolute = abs();
    final text = absolute == absolute.roundToDouble()
        ? absolute.toStringAsFixed(0)
        : absolute.toStringAsFixed(fractionDigits);
    return '${negative ? '-' : ''}${_thousands(text)}';
  }
}

/// 千位加分隔符
String _thousands(String text) {
  final sign = text.startsWith('-') ? '-' : '';
  final unsignedText = sign.isEmpty ? text : text.substring(1);
  final dot = unsignedText.indexOf('.');
  final intPart = dot < 0 ? unsignedText : unsignedText.substring(0, dot);
  final fracPart = dot < 0 ? '' : unsignedText.substring(dot);
  final formatted = intPart.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => ',',
  );
  return '$sign$formatted$fracPart';
}
