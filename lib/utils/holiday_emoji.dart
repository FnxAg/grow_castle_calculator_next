import 'package:lunar/lunar.dart';

String? holidayEmojiForDate(DateTime date) {
  final lunar = Lunar.fromDate(date);
  final lunarMonth = lunar.getMonth();
  final lunarDay = lunar.getDay();

  if (lunar.getJieQi() == '清明') return '🌿';
  if (lunarMonth == 1 && lunarDay >= 1 && lunarDay <= 7) return '🧧';
  if (lunarMonth == 1 && lunarDay == 15) return '🏮';
  if (lunarMonth == 5 && lunarDay == 5) return '🐉';
  if (lunarMonth == 7 && lunarDay == 7) return '💝';
  if (lunarMonth == 8 && lunarDay == 15) return '🥮';
  if (lunarMonth == 9 && lunarDay == 9) return '🍂';
  if (lunarMonth == 12 && lunarDay == 8) return '🥣';
  if (lunar.getFestivals().contains('除夕')) return '🧨';

  if (date.month == 1 && date.day == 1) return '🎉';
  if (date.month == 2 && date.day == 14) return '❤️';
  if (date.month == 3 && date.day == 17) return '🍀';
  if (date.month == 4 && date.day == 1) return '🤡';
  if (_isEaster(date)) return '🐣';
  if (date.month == 10 && date.day == 31) return '🎃';
  if (_isUsThanksgiving(date)) return '🦃';
  if (date.month == 12 && date.day == 24) return '🍎';
  if (date.month == 12 && date.day == 25) return '🎄';

  return null;
}

bool _isEaster(DateTime date) {
  final year = date.year;
  final a = year % 19;
  final b = year ~/ 100;
  final c = year % 100;
  final d = b ~/ 4;
  final e = b % 4;
  final f = (b + 8) ~/ 25;
  final g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - d - g + 15) % 30;
  final i = c ~/ 4;
  final k = c % 4;
  final l = (32 + 2 * e + 2 * i - h - k) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final month = (h + l - 7 * m + 114) ~/ 31;
  final day = (h + l - 7 * m + 114) % 31 + 1;
  return date.month == month && date.day == day;
}

bool _isUsThanksgiving(DateTime date) =>
    date.month == 11 &&
    date.weekday == DateTime.thursday &&
    date.day >= 22 &&
    date.day <= 28;
