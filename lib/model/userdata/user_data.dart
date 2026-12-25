/// 用户数据模型：不可变数据类 + JSON 序列化 + schema 迁移
library;

import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:grow_castle_calculator_next/core/calc/wave_speed.dart';

part 'user_data.freezed.dart';
part 'user_data.g.dart';

@freezed
abstract class UserData with _$UserData {
  const factory UserData({
    required String username,
    @Default(false) bool isDefault,
    @Default(UserData.currentVersion) int version,
    @Default('') String guild,
    @Default([1, 2]) List<int> cardIds,
    @Default({1: true, 2: true}) Map<int, bool> applyFlags,
    @Default(<int, String>{}) Map<int, String> textValues,
    @Default(<int, String>{}) Map<int, String> numberValues,
    @Default(<int, double>{}) Map<int, double> unitGold,
    @Default(0.0) double totalGold,
    @Default(1) int wave,
    @Default(0) int seasonWave,
    @Default(0.0) double gp,
    @Default(0.0) double gpCN,
    @Default(false) bool onlineQuery,
    @Default(0) int infiniteColony,
    @JsonKey(unknownEnumValue: GameSpeed.x2)
    @Default(GameSpeed.x2)
    GameSpeed gameSpeed,
    @JsonKey(unknownEnumValue: ChronoBonus.white)
    @Default(ChronoBonus.white)
    ChronoBonus chronoBonus,
    @Default(false) bool horn,
    @Default(false) bool goldenHorn,
    @JsonKey(unknownEnumValue: DevilHornSkip.none)
    @Default(DevilHornSkip.none)
    DevilHornSkip devilHornSkip,
    @JsonKey(unknownEnumValue: WaveStatus.gab)
    @Default(WaveStatus.gab)
    WaveStatus waveStatus,
    @Default(0.0) double gabTime,
    @Default(0.0) double gabBonus,
    @Default(0.0) double tabTime,
    @Default(0) int icCooldownSkill,
    @Default(0) int icGoldSkill,
    @Default(false) bool equipWheel,
    @Default(false) bool equipWhip,
    @Default(false) bool seasonColony,
    @Default(false) bool goldenTree,
  }) = _UserData;

  factory UserData.fromJson(Map<String, dynamic> json) =>
      _$UserDataFromJson(json);

  static const int currentVersion = 2;
  static const String defaultUsername = 'Default User';

  /// 用户名 / 公会名归一化（大小写不敏感）
  static String normalizeName(String s) => s.trim().toLowerCase();

  static bool isOutdated(Map<dynamic, dynamic> map) =>
      _asInt(map['version'], 1) < currentVersion;

  /// 逐级迁移原始数据到当前版本，已是最新时原样返回
  static Map<String, dynamic> migrate(Map<dynamic, dynamic> raw) {
    var map = Map<String, dynamic>.from(raw);
    var v = _asInt(map['version'], 1);
    while (v < currentVersion) {
      switch (v) {
        case 1:
          // v1 -> v2：嵌套结构扁平化，跳波参数改存枚举名
          final info = map['info'] is Map
              ? Map<String, dynamic>.from(map['info'] as Map)
              : const <String, dynamic>{};
          final data = map['data'] is Map
              ? Map<String, dynamic>.from(map['data'] as Map)
              : const <String, dynamic>{};
          final setting = map['setting'] is Map
              ? Map<String, dynamic>.from(map['setting'] as Map)
              : const <String, dynamic>{};
          map = <String, dynamic>{
            'username': map['username'] ?? defaultUsername,
            'isDefault': map['isDefault'] == true,
            'guild': map['guild'] ?? '',
            'cardIds': _intList(info['cardIds']),
            'applyFlags': _boolMap(info['applyFlags']),
            'textValues': _stringMap(info['textValues']),
            'numberValues': _stringMap(info['numberValues']),
            'unitGold': _doubleMap(data['unitGold']),
            'totalGold': data['totalGold'],
            'wave': data['wave'],
            'seasonWave': data['seasonWave'],
            'gp': data['gp'],
            'gpCN': data['gpCN'],
            'onlineQuery': setting['onlineQuery'],
            'infiniteColony': data['infiniteColony'],
            'gameSpeed': switch (_asInt(data['gameSpeed'], 0)) {
              // 1 => GameSpeed.x2pads.name,
              2 => GameSpeed.x3.name,
              _ => GameSpeed.x2.name,
            },
            'chronoBonus': switch (_asInt(data.remove('chronoClass'), 0)) {
              1 => ChronoBonus.yellow.name,
              2 => ChronoBonus.blue.name,
              _ => ChronoBonus.white.name,
            },
            'horn': data['horn'],
            'goldenHorn': data['goldenHorn'],
            'devilHornSkip': switch (_asInt(data['devilHornSkip'], 1)) {
              2 => DevilHornSkip.plus1.name,
              3 => DevilHornSkip.plus2.name,
              4 => DevilHornSkip.plus3.name,
              5 => DevilHornSkip.plus4.name,
              6 => DevilHornSkip.plus5.name,
              _ => DevilHornSkip.none.name,
            },
            'waveStatus': _asBool(data.remove('isGoldAutoBattle'), true)
                ? WaveStatus.gab.name
                : WaveStatus.tab.name,
            'gabTime': data['gabTime'],
            'gabBonus': data['gabBonus'],
            'tabTime': data['tabTime'],
            'icCooldownSkill': data['icCooldown'],
            'icGoldSkill': data['icGold'],
            'equipWheel': data['equipWheel'],
            'equipWhip': data['equipWhip'],
            'seasonColony': data['seasonColony'],
            'goldenTree': data['goldenTree'],
          };
          break;
      }
      v++;
    }
    map['version'] = v;
    return map;
  }

  static int _asInt(Object? value, int fallback) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static bool _asBool(Object? value, bool fallback) =>
      value is bool ? value : fallback;

  static List<int> _intList(Object? value) {
    if (value is! List) return const [1, 2];
    final result = <int>[];
    for (final entry in value) {
      final n = entry is num ? entry.toInt() : int.tryParse('$entry');
      if (n != null) result.add(n);
    }
    return result;
  }

  static Map<String, bool> _boolMap(Object? value) => {
        if (value is Map)
          for (final entry in value.entries)
            if (int.tryParse(entry.key.toString()) != null)
              entry.key.toString(): entry.value == true,
      };

  static Map<String, String> _stringMap(Object? value) => {
        if (value is Map)
          for (final entry in value.entries)
            if (int.tryParse(entry.key.toString()) != null)
              entry.key.toString(): entry.value?.toString() ?? '',
      };

  static Map<String, double> _doubleMap(Object? value) => {
        if (value is Map)
          for (final entry in value.entries)
            if (int.tryParse(entry.key.toString()) != null)
              entry.key.toString(): (entry.value as num?)?.toDouble() ?? 0.0,
      };
}
