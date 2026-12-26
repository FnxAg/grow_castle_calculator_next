library;

class CdCharacter {
  const CdCharacter(this.name, this.baseCd);

  final String name;
  final double baseCd;
}

const List<CdCharacter> cdCharacters = [
  CdCharacter('白袍', 30),
  CdCharacter('黑袍', 30),
  CdCharacter('青蛙', 60),
  CdCharacter('闹钟（黄闹）', 60),
  CdCharacter('闹钟（蓝闹）', 75),
  CdCharacter('修补（左）', 100),
  CdCharacter('修补（右）', 50),
  CdCharacter('魅魔', 25),
  CdCharacter('炸弹人', 30),
  CdCharacter('伊丽莎白（左）', 20),
  CdCharacter('伊丽莎白（右）', 30),
  CdCharacter('冰术士', 20),
  CdCharacter('波塞冬', 30),
  CdCharacter('三弓（黄毛、绿叶、骨弓）', 25),
  CdCharacter('三法（冰法、电法、火法）', 25),
  CdCharacter('地震', 25),
  CdCharacter('金币鼓', 180),
  CdCharacter('牧师', 30),
  CdCharacter('四人召（小巨、投矛、骑士、天使）', 30),
  CdCharacter('巫毒', 30),
  CdCharacter('小炮', 40),
  CdCharacter('城墙', 70),
  CdCharacter('三女巫（自动召唤）', 20),
  CdCharacter('三女巫（技能召唤）', 30),
  CdCharacter('刺客', 30),
  CdCharacter('小飞机', 30),
  CdCharacter('风女', 30),
  CdCharacter('宙斯（被动技能）', 8),
  CdCharacter('宙斯（主动技能）', 30),
  CdCharacter('石巨人', 30),
  CdCharacter('盗贼', 35),
  CdCharacter('奇异石', 25),
];

const double cdFromSpring = 0.15;
const double cdFromGuild = 0.02;

const double cdPerSkill = 0.025;
const int maxCdwSkill = 20;
const int maxCdeSkill = 25;
const int maxCdbSkill = 1;

/// 面板 CD 及计算中间值
class CdCalculation {
  const CdCalculation({required this.panelCd, required this.denominator});

  final double panelCd;
  final double denominator;
}

CdCalculation? calculateCd({
  required double baseCd,
  required int cde,
  required bool maxSkill,
  required bool equipSpring,
  required bool maxGuildSkill,
  required bool equipCdRune,
  required bool sharedSand,
  required double equipWhiteCdPercent,
  required double equipRedCd,
}) {
  if (baseCd <= 0) return null;

  final baseSkill = maxSkill ? maxCdwSkill * cdPerSkill : 0;
  final spring = equipSpring ? cdFromSpring : 0;
  final guild = maxGuildSkill ? cdFromGuild : 0;
  final baseCdSkill = baseSkill + spring + guild;

  final rune = equipCdRune ? maxCdbSkill * cdPerSkill : 0;
  final cdeValue = cde * cdPerSkill;
  final denominator = 1 + baseCdSkill + cdeValue + rune;
  
  var value = baseCd / denominator;
  if (sharedSand) value -= 1;
  final panelCd = value * (1 - equipWhiteCdPercent / 100) - equipRedCd;
  return CdCalculation(panelCd: panelCd, denominator: denominator);
}
