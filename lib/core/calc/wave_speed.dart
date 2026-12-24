library;

enum GameSpeed { x1, x2, x3 }

enum ChronoBonus { none, white, yellow, blue }

enum WaveStatus { fab, gab, tab }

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

double getWph({
  required DevilHornSkip devilHornSkip,
  required WaveStatus waveStatus,
  required GameSpeed gameSpeed,
  required ChronoBonus chronoBonus,
  required bool equipHorn,
  required bool equipGoldenHorn,
}) {
  final br = getRwph(
    gameSpeed: gameSpeed,
    chronoBonus: chronoBonus,
    equipHorn: equipHorn,
    equipGoldenHorn: equipGoldenHorn,
  );
  final ew = waveStatus == WaveStatus.tab ? br * 0.6 : 0;
  final w = br * devilHornSkipMap[devilHornSkip]! + ew;
  return w;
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
