import 'package:grow_castle_calculator_next/core/calc/wave_speed.dart';
import 'package:material_ui/material_ui.dart';

/// 波速快照格网：底色随档位着色，缺失数据呈灰底空位。
class WphGrid extends StatelessWidget {
  const WphGrid({super.key, required this.wphs, this.wph});

  final List<int?> wphs;

  /// 基准 WPH，用于划分档位；为 null 时不按档位着色
  final int? wph;

  @override
  Widget build(BuildContext context) {
    final schema = Theme.of(context).colorScheme;
    final isLightTheme = schema.brightness == Brightness.light;
    final downColor = isLightTheme ? Colors.red.shade800 : Colors.red.shade300;
    final slowColor = isLightTheme
        ? Colors.cyanAccent.shade700
        : Colors.cyan.shade300;
    final passiveColor = isLightTheme
        ? Colors.blue.shade800
        : Colors.blue.shade300;
    final skipWhiteColor = isLightTheme
        ? Colors.green.shade800
        : Colors.green.shade300;
    final skipOrangeColor = isLightTheme
        ? Colors.deepOrange.shade800
        : Colors.orange.shade300;
    Color? colorOf(int? value) {
      final base = wph;
      if (base == null) {
        return value == null ? null : schema.primary;
      }
      return switch (value) {
        null => null,
        final value when value < 0 => downColor,
        final value when value == 0 => downColor,
        final value when value <= base * 0.95 => slowColor,
        final value when value <= base * 1.05 => passiveColor,
        final value when value <= base * 1.5 => skipWhiteColor,
        _ => skipOrangeColor,
      };
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const minCell = 48.0;
        const spacing = 6.0;
        final perRow = ((constraints.maxWidth + spacing) / (minCell + spacing))
            .floor();
        final rows = <List<int?>>[];
        for (var i = 0; i < wphs.length; i += perRow) {
          final end = i + perRow < wphs.length ? i + perRow : wphs.length;
          rows.add(wphs.sublist(i, end));
        }
        final cellWidth =
            (constraints.maxWidth - spacing * (perRow - 1)) / perRow;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var r = 0; r < rows.length; r++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: r == rows.length - 1 ? 0 : spacing,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < rows[r].length; i++) ...[
                      if (i > 0) const SizedBox(width: spacing),
                      _WphCell(
                        width: cellWidth,
                        value: rows[r][i],
                        color: colorOf(rows[r][i]),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// 单个波速快照格：底色随档位着色，缺失数据呈灰底空位。
class _WphCell extends StatelessWidget {
  const _WphCell({required this.width, required this.value, this.color});

  final double width;
  final int? value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLight = scheme.brightness == Brightness.light;
    final isMissing = value == null;
    final tint = color ?? scheme.onSurface;
    return Container(
      width: width,
      height: 30.0,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tint.withAlpha(
          isMissing ? (isLight ? 12 : 20) : (isLight ? 28 : 42),
        ),
        borderRadius: BorderRadius.circular(9.0),
        border: Border.all(
          color: tint.withAlpha(
            isMissing ? (isLight ? 30 : 40) : (isLight ? 76 : 96),
          ),
          width: 0.8,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value?.toString() ?? '-',
            style: TextStyle(
              fontSize: 13.0,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
              height: 1.0,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: isMissing
                  ? scheme.onSurfaceVariant.withAlpha(isLight ? 140 : 160)
                  : color,
            ),
          ),
        ),
      ),
    );
  }
}

final _maxTheoreticalWph = getTabWph(
  devilHornSkip: DevilHornSkip.plus5,
  gameSpeed: GameSpeed.x3,
  chronoBonus: ChronoBonus.blue,
  equipHorn: true,
  equipGoldenHorn: true,
  equipMilitaryBandF: true,
  equipOrcBand: true,
);

/// 从波速快照中推断被动档基准 WPH。
int inferPassiveWph(List<int?> wphs) {
  final upperBound = (_maxTheoreticalWph * 1.03).ceil();
  final validValues = wphs
      .where((value) => value != null && value >= 0 && value <= upperBound)
      .cast<int>()
      .toList();
  if (validValues.isEmpty || validValues.every((value) => value == 0)) {
    return 0;
  }

  // A zero snapshot must not become the baseline when positive observations
  // exist; it represents an inactive or incomplete measurement instead.
  final values = <int>[];
  final segments = <List<int>>[];
  var segment = <int>[];
  for (final value in wphs) {
    if (value == null || value <= 0 || value > upperBound) {
      if (segment.isNotEmpty) segments.add(segment);
      segment = <int>[];
      continue;
    }
    values.add(value);
    segment.add(value);
  }
  if (segment.isNotEmpty) segments.add(segment);

  var bestSegment = <int>[];
  for (final candidate in segments) {
    final stable = _findStableSegment(candidate, upperBound);
    if (stable.length > bestSegment.length ||
        (stable.length == bestSegment.length &&
            _median(stable) < _median(bestSegment))) {
      bestSegment = stable;
    }
  }
  final passive = _median(bestSegment.isEmpty ? values : bestSegment);
  return passive.round().clamp(0, upperBound);
}

List<int> _findStableSegment(List<int> values, int upperBound) {
  var bestStart = 0;
  var bestLength = 0;
  var bestMedian = double.infinity;
  for (var start = 0; start < values.length; start++) {
    var minimum = values[start];
    var maximum = values[start];
    var end = start;
    while (end + 1 < values.length) {
      final next = values[end + 1];
      final nextMinimum = minimum < next ? minimum : next;
      final nextMaximum = maximum > next ? maximum : next;
      final tolerance = (nextMaximum * 0.03).ceil().clamp(2, upperBound);
      if (nextMaximum - nextMinimum > tolerance) break;
      minimum = nextMinimum;
      maximum = nextMaximum;
      end++;
    }

    final length = end - start + 1;
    final median = _median(values.sublist(start, end + 1));
    if (length > bestLength || (length == bestLength && median < bestMedian)) {
      bestStart = start;
      bestLength = length;
      bestMedian = median;
    }
  }

  return values.sublist(bestStart, bestStart + bestLength);
}

double _median(List<int> values) {
  final sorted = [...values]..sort();
  final middle = sorted.length ~/ 2;
  if (sorted.length.isOdd) return sorted[middle].toDouble();
  return (sorted[middle - 1] + sorted[middle]) / 2;
}
