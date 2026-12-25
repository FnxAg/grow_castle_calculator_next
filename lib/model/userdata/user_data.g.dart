// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserData _$UserDataFromJson(Map<String, dynamic> json) => _UserData(
  username: json['username'] as String,
  isDefault: json['isDefault'] as bool? ?? false,
  version: (json['version'] as num?)?.toInt() ?? UserData.currentVersion,
  guild: json['guild'] as String? ?? '',
  cardIds:
      (json['cardIds'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const [1, 2],
  applyFlags:
      (json['applyFlags'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(int.parse(k), e as bool),
      ) ??
      const {1: true, 2: true},
  textValues:
      (json['textValues'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(int.parse(k), e as String),
      ) ??
      const <int, String>{},
  numberValues:
      (json['numberValues'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(int.parse(k), e as String),
      ) ??
      const <int, String>{},
  unitGold:
      (json['unitGold'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(int.parse(k), (e as num).toDouble()),
      ) ??
      const <int, double>{},
  totalGold: (json['totalGold'] as num?)?.toDouble() ?? 0.0,
  wave: (json['wave'] as num?)?.toInt() ?? 1,
  seasonWave: (json['seasonWave'] as num?)?.toInt() ?? 0,
  gp: (json['gp'] as num?)?.toDouble() ?? 0.0,
  gpCN: (json['gpCN'] as num?)?.toDouble() ?? 0.0,
  onlineQuery: json['onlineQuery'] as bool? ?? false,
  infiniteColony: (json['infiniteColony'] as num?)?.toInt() ?? 0,
  gameSpeed:
      $enumDecodeNullable(
        _$GameSpeedEnumMap,
        json['gameSpeed'],
        unknownValue: GameSpeed.x2,
      ) ??
      GameSpeed.x2,
  chronoBonus:
      $enumDecodeNullable(
        _$ChronoBonusEnumMap,
        json['chronoBonus'],
        unknownValue: ChronoBonus.white,
      ) ??
      ChronoBonus.white,
  horn: json['horn'] as bool? ?? false,
  goldenHorn: json['goldenHorn'] as bool? ?? false,
  devilHornSkip:
      $enumDecodeNullable(
        _$DevilHornSkipEnumMap,
        json['devilHornSkip'],
        unknownValue: DevilHornSkip.none,
      ) ??
      DevilHornSkip.none,
  waveStatus:
      $enumDecodeNullable(
        _$WaveStatusEnumMap,
        json['waveStatus'],
        unknownValue: WaveStatus.gab,
      ) ??
      WaveStatus.gab,
  gabTime: (json['gabTime'] as num?)?.toDouble() ?? 0.0,
  gabBonus: (json['gabBonus'] as num?)?.toDouble() ?? 0.0,
  tabTime: (json['tabTime'] as num?)?.toDouble() ?? 0.0,
  icCooldownSkill: (json['icCooldownSkill'] as num?)?.toInt() ?? 0,
  icGoldSkill: (json['icGoldSkill'] as num?)?.toInt() ?? 0,
  equipWheel: json['equipWheel'] as bool? ?? false,
  equipWhip: json['equipWhip'] as bool? ?? false,
  seasonColony: json['seasonColony'] as bool? ?? false,
  goldenTree: json['goldenTree'] as bool? ?? false,
);

Map<String, dynamic> _$UserDataToJson(_UserData instance) => <String, dynamic>{
  'username': instance.username,
  'isDefault': instance.isDefault,
  'version': instance.version,
  'guild': instance.guild,
  'cardIds': instance.cardIds,
  'applyFlags': instance.applyFlags.map((k, e) => MapEntry(k.toString(), e)),
  'textValues': instance.textValues.map((k, e) => MapEntry(k.toString(), e)),
  'numberValues': instance.numberValues.map(
    (k, e) => MapEntry(k.toString(), e),
  ),
  'unitGold': instance.unitGold.map((k, e) => MapEntry(k.toString(), e)),
  'totalGold': instance.totalGold,
  'wave': instance.wave,
  'seasonWave': instance.seasonWave,
  'gp': instance.gp,
  'gpCN': instance.gpCN,
  'onlineQuery': instance.onlineQuery,
  'infiniteColony': instance.infiniteColony,
  'gameSpeed': _$GameSpeedEnumMap[instance.gameSpeed]!,
  'chronoBonus': _$ChronoBonusEnumMap[instance.chronoBonus]!,
  'horn': instance.horn,
  'goldenHorn': instance.goldenHorn,
  'devilHornSkip': _$DevilHornSkipEnumMap[instance.devilHornSkip]!,
  'waveStatus': _$WaveStatusEnumMap[instance.waveStatus]!,
  'gabTime': instance.gabTime,
  'gabBonus': instance.gabBonus,
  'tabTime': instance.tabTime,
  'icCooldownSkill': instance.icCooldownSkill,
  'icGoldSkill': instance.icGoldSkill,
  'equipWheel': instance.equipWheel,
  'equipWhip': instance.equipWhip,
  'seasonColony': instance.seasonColony,
  'goldenTree': instance.goldenTree,
};

const _$GameSpeedEnumMap = {
  GameSpeed.x1: 'x1',
  GameSpeed.x2: 'x2',
  GameSpeed.x3: 'x3',
};

const _$ChronoBonusEnumMap = {
  ChronoBonus.none: 'none',
  ChronoBonus.white: 'white',
  ChronoBonus.yellow: 'yellow',
  ChronoBonus.blue: 'blue',
};

const _$DevilHornSkipEnumMap = {
  DevilHornSkip.none: 'none',
  DevilHornSkip.plus1: 'plus1',
  DevilHornSkip.plus2: 'plus2',
  DevilHornSkip.plus3: 'plus3',
  DevilHornSkip.plus4: 'plus4',
  DevilHornSkip.plus5: 'plus5',
};

const _$WaveStatusEnumMap = {
  WaveStatus.fab: 'fab',
  WaveStatus.gab: 'gab',
  WaveStatus.tab: 'tab',
};
