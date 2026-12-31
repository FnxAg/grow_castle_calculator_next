import 'package:grow_castle_calculator_next/core/calc/gold_income.dart';
import 'package:grow_castle_calculator_next/core/calc/wave_speed.dart';
import 'package:grow_castle_calculator_next/model/userdata/user_data.dart';

typedef IcBreakEvenResult = ({
  double tabOpportunityCost,
  double dailyColonyGain,
  double? breakEvenDays,
});

IcBreakEvenResult calculateIcBreakEven({
  required UserData user,
  required int icGrowthValue,
  required int costTimeMinutes,
}) {
  final rwph = getRwph(
    gameSpeed: user.gameSpeed,
    chronoBonus: user.chronoBonus,
    equipHorn: user.horn,
    equipGoldenHorn: user.goldenHorn,
  );
  final tabGoldPerWave = gabCost(user.wave) * (1 + user.gabBonus / 100);
  final tabOpportunityCost =
      tabGoldPerWave * rwph * costTimeMinutes / 60;

  double dailyColonyIncome(int infiniteColony) =>
      getDailyIncomeBreakdown(
        wave: user.wave,
        gameSpeed: user.gameSpeed,
        chronoBonus: user.chronoBonus,
        equipHorn: user.horn,
        equipGoldenHorn: user.goldenHorn,
        infiniteColony: infiniteColony,
        icCooldownSkill: user.icCooldownSkill,
        icGoldSkill: user.icGoldSkill,
        equipWheel: user.equipWheel,
        equipWhip: user.equipWhip,
        fabTime: user.fabTime,
        gabTime: user.gabTime,
        gabBonus: user.gabBonus,
        tabTime: user.tabTime,
        seasonColony: user.seasonColony,
        goldenTree: user.goldenTree,
      ).colony;

  final dailyColonyGain =
      dailyColonyIncome(user.infiniteColony + icGrowthValue) -
      dailyColonyIncome(user.infiniteColony);

  return (
    tabOpportunityCost: tabOpportunityCost,
    dailyColonyGain: dailyColonyGain,
    breakEvenDays: dailyColonyGain > 0
        ? tabOpportunityCost / dailyColonyGain
        : null,
  );
}
