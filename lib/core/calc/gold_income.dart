library;

// ignore: always_use_package_imports
import 'wave_speed.dart';

const baseColonyGold = 1377406;

double adGold(int wave) => wave * 2160;

double gabCost(num wave) {
  return 456.0 * wave - 29264;
}

({double colony, double autoBattle, double other, double total})
getDailyIncomeBreakdown({
  required int wave,
  required GameSpeed gameSpeed,
  required ChronoBonus chronoBonus,
  required bool equipHorn,
  required bool equipGoldenHorn,
  required int infiniteColony,
  required int icCooldownSkill,
  required int icGoldSkill,
  required bool equipWheel,
  required bool equipWhip,
  required double fabTime,
  required double gabTime,
  required double gabBonus,
  required double tabTime,
  required bool seasonColony,
  required bool goldenTree,
}) {
  final w0 = wave;
  final activeTime = fabTime + gabTime + tabTime;
  final f0 = gameSpeedMap[gameSpeed]! * chronoBonusMap[chronoBonus]!;
  final rwph = getRwph(
    gameSpeed: gameSpeed,
    chronoBonus: chronoBonus,
    equipHorn: equipHorn,
    equipGoldenHorn: equipGoldenHorn,
  );
  final secondsPerWave = 3600 / rwph;
  final f5 = icGoldSkill + (equipWhip ? 15 : 0);

  final goldPerCart =
      (infiniteColony * 5400 + baseColonyGold) / 1.2 * (1.2 + 0.01 * f5);
  final secondsPerCart =
      60 / ((icCooldownSkill * 0.005 + 1.1) + (equipWheel ? 0.15 : 0));
  final cartsPerHour =
      ((secondsPerWave - waveInterval) * f0 + waveInterval) *
      3600 /
      secondsPerWave /
      secondsPerCart;
  final colonyGoldPerDay = goldPerCart * cartsPerHour * activeTime;

  final gCost = gabCost(w0);
  final gabBenefitGoldPerWave = gCost * gabBonus * 0.01;
  final gabBenefitGoldPerHour = 3600 / secondsPerWave * gabBenefitGoldPerWave;
  final gabBenefitGoldPerDay = gabBenefitGoldPerHour * gabTime;

  final tabGoldPerWave = gCost * (1 + gabBonus * 0.01);
  final tabGoldPerHour = tabGoldPerWave * (3600 / secondsPerWave);
  final tabGoldPerDay = tabGoldPerHour * tabTime;

  final goldenTreeGoldPerHour = 48 / 456 * gCost * 3600 / secondsPerWave / 2;
  final goldenTreeGoldPerDay = goldenTree
      ? (activeTime * goldenTreeGoldPerHour)
      : 0.0;

  final seasonalColonyGoldPerHour = 16 * adGold(w0) / 24;
  final seasonalColonyGoldPerDay = seasonColony
      ? seasonalColonyGoldPerHour * 24
      : 0.0;

  return (
    colony: colonyGoldPerDay,
    autoBattle: gabBenefitGoldPerDay + tabGoldPerDay,
    other: goldenTreeGoldPerDay + seasonalColonyGoldPerDay,
    total:
        colonyGoldPerDay +
        gabBenefitGoldPerDay +
        tabGoldPerDay +
        goldenTreeGoldPerDay +
        seasonalColonyGoldPerDay,
  );
}

double getDailyIncome({
  required int wave,
  required GameSpeed gameSpeed,
  required ChronoBonus chronoBonus,
  required bool equipHorn,
  required bool equipGoldenHorn,
  required int infiniteColony,
  required int icCooldown,
  required int icGold,
  required bool equipWheel,
  required bool equipWhip,
  required double fabTime,
  required double gabTime,
  required double gabBonus,
  required double tabTime,
  required bool seasonColony,
  required bool goldenTree,
}) {
  return getDailyIncomeBreakdown(
    wave: wave,
    gameSpeed: gameSpeed,
    chronoBonus: chronoBonus,
    equipHorn: equipHorn,
    equipGoldenHorn: equipGoldenHorn,
    infiniteColony: infiniteColony,
    icCooldownSkill: icCooldown,
    icGoldSkill: icGold,
    equipWheel: equipWheel,
    equipWhip: equipWhip,
    fabTime: fabTime,
    gabTime: gabTime,
    gabBonus: gabBonus,
    tabTime: tabTime,
    seasonColony: seasonColony,
    goldenTree: goldenTree,
  ).total;
}

double calcGp({required num wave, required num gold}) {
  final w = wave.toDouble();
  return gold / (0.5 * (310 + w * 310) * w) * 100;
}

double calcGpCN({required num wave, required num gold}) {
  final w = wave.toDouble();
  return gold / (w * w);
}
