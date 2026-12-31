library;

enum GameSpeed { x1, x2, x3 }

enum ChronoBonus { none, white, yellow, blue }

enum DevilHornSkip { none, plus1, plus2, plus3, plus4, plus5 }

const baseWaveTime = 94;
const waveInterval = 2.0;
const Map<GameSpeed, int> gameSpeedMap = {
  GameSpeed.x1: 1,
  GameSpeed.x2: 2,
  GameSpeed.x3: 3,
};
const Map<ChronoBonus, double> chronoBonusMap = {
  ChronoBonus.none: 1,
  ChronoBonus.white: 1.1,
  ChronoBonus.yellow: 1.14,
  ChronoBonus.blue: 1.2,
};
const Map<DevilHornSkip, int> devilHornSkipMap = {
  DevilHornSkip.none: 1,
  DevilHornSkip.plus1: 2,
  DevilHornSkip.plus2: 3,
  DevilHornSkip.plus3: 4,
  DevilHornSkip.plus4: 5,
  DevilHornSkip.plus5: 6,
};
const double hornRatio = 0.1;
const double goldenHornRatio = 0.3;
const double militaryBandFRatio = 0.4;
const double orcBandRatio = 0.2;

double _wphFromRwph(
  double rwph,
  DevilHornSkip devilHornSkip, {
  bool tab = false,
  bool equipMilitaryBandF = false,
  bool equipOrcBand = false,
}) {
  final base = rwph * devilHornSkipMap[devilHornSkip]!;
  if (!tab) return base;
  final bonus =
      (equipMilitaryBandF ? militaryBandFRatio : 0) +
      (equipOrcBand ? orcBandRatio : 0);
  return base + rwph * bonus;
}

/// 理论 WPH（FAB / GAB 等非 TAB 状态）
double getWph({
  required DevilHornSkip devilHornSkip,
  required GameSpeed gameSpeed,
  required ChronoBonus chronoBonus,
  required bool equipHorn,
  required bool equipGoldenHorn,
}) => _wphFromRwph(
  getRwph(
    gameSpeed: gameSpeed,
    chronoBonus: chronoBonus,
    equipHorn: equipHorn,
    equipGoldenHorn: equipGoldenHorn,
  ),
  devilHornSkip,
);

/// TAB 状态下的理论 WPH
double getTabWph({
  required DevilHornSkip devilHornSkip,
  required GameSpeed gameSpeed,
  required ChronoBonus chronoBonus,
  required bool equipHorn,
  required bool equipGoldenHorn,
  required bool equipMilitaryBandF,
  required bool equipOrcBand,
}) => _wphFromRwph(
  getRwph(
    gameSpeed: gameSpeed,
    chronoBonus: chronoBonus,
    equipHorn: equipHorn,
    equipGoldenHorn: equipGoldenHorn,
  ),
  devilHornSkip,
  tab: true,
  equipMilitaryBandF: equipMilitaryBandF,
  equipOrcBand: equipOrcBand,
);

/// 按每日各状态时长加权后的理论 WPH；无有效时长时按非 TAB 计
double getWeightedWph({
  required DevilHornSkip devilHornSkip,
  required GameSpeed gameSpeed,
  required ChronoBonus chronoBonus,
  required bool equipHorn,
  required bool equipGoldenHorn,
  required bool equipMilitaryBandF,
  required bool equipOrcBand,
  required double fabTime,
  required double gabTime,
  required double tabTime,
}) {
  final rwph = getRwph(
    gameSpeed: gameSpeed,
    chronoBonus: chronoBonus,
    equipHorn: equipHorn,
    equipGoldenHorn: equipGoldenHorn,
  );
  final base = _wphFromRwph(rwph, devilHornSkip);
  final activeTime = fabTime + gabTime + tabTime;
  if (activeTime <= 0) return base;
  final tab = _wphFromRwph(
    rwph,
    devilHornSkip,
    tab: true,
    equipMilitaryBandF: equipMilitaryBandF,
    equipOrcBand: equipOrcBand,
  );
  return (base * (fabTime + gabTime) + tab * tabTime) / activeTime;
}

double getRwph({
  required GameSpeed gameSpeed,
  required ChronoBonus chronoBonus,
  required bool equipHorn,
  required bool equipGoldenHorn,
}) {
  final gs = gameSpeedMap[gameSpeed]! * chronoBonusMap[chronoBonus]!;
  final h =
      1 + (equipHorn ? hornRatio : 0) + (equipGoldenHorn ? goldenHornRatio : 0);
  final r = 3600 / (baseWaveTime / (gs * h) + waveInterval);
  return r;
}
