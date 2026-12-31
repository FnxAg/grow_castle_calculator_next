import 'package:grow_castle_calculator_next/core/service/api.dart';

/// 赛季已经过的百分比（历史赛季按已结束计）
double? seasonProgress(SeasonRange? season, {DateTime? now}) {
  final start = season?.start;
  final end = season?.end;
  if (start == null || end == null) return null;
  final total = end.difference(start).inSeconds;
  if (total <= 0) return null;
  final elapsed = (now ?? DateTime.now()).difference(start).inSeconds;
  return (elapsed / total).clamp(0.0, 1.0);
}

/// 赛季时间（小时）
double? seasonDuration(SeasonRange? season) {
  final start = season?.start;
  final end = season?.end;
  if (start == null || end == null) return null;
  return end.difference(start).inSeconds / Duration.secondsPerHour;
}
