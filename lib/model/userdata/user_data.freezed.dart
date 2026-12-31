// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserData implements DiagnosticableTreeMixin {

 String get username; bool get isDefault; int get version; String get guild; List<int> get cardIds; Map<int, bool> get applyFlags; Map<int, String> get textValues; Map<int, String> get numberValues; Map<int, double> get unitGold; double get totalGold; int get wave; int get seasonWave; double get gp; double get gpCN; bool get onlineQuery; int get infiniteColony;@JsonKey(unknownEnumValue: GameSpeed.x2) GameSpeed get gameSpeed;@JsonKey(unknownEnumValue: ChronoBonus.white) ChronoBonus get chronoBonus; bool get horn; bool get goldenHorn; bool get militaryBandF; bool get orcBand;@JsonKey(unknownEnumValue: DevilHornSkip.none) DevilHornSkip get devilHornSkip; double get fabTime; double get gabTime; double get gabBonus; double get tabTime; int get icCooldownSkill; int get icGoldSkill; bool get equipWheel; bool get equipWhip; bool get seasonColony; bool get goldenTree;
/// Create a copy of UserData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserDataCopyWith<UserData> get copyWith => _$UserDataCopyWithImpl<UserData>(this as UserData, _$identity);

  /// Serializes this UserData to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as UserData;
  properties
    ..add(DiagnosticsProperty('type', 'UserData'))
    ..add(DiagnosticsProperty('username', _this.username))..add(DiagnosticsProperty('isDefault', _this.isDefault))..add(DiagnosticsProperty('version', _this.version))..add(DiagnosticsProperty('guild', _this.guild))..add(DiagnosticsProperty('cardIds', _this.cardIds))..add(DiagnosticsProperty('applyFlags', _this.applyFlags))..add(DiagnosticsProperty('textValues', _this.textValues))..add(DiagnosticsProperty('numberValues', _this.numberValues))..add(DiagnosticsProperty('unitGold', _this.unitGold))..add(DiagnosticsProperty('totalGold', _this.totalGold))..add(DiagnosticsProperty('wave', _this.wave))..add(DiagnosticsProperty('seasonWave', _this.seasonWave))..add(DiagnosticsProperty('gp', _this.gp))..add(DiagnosticsProperty('gpCN', _this.gpCN))..add(DiagnosticsProperty('onlineQuery', _this.onlineQuery))..add(DiagnosticsProperty('infiniteColony', _this.infiniteColony))..add(DiagnosticsProperty('gameSpeed', _this.gameSpeed))..add(DiagnosticsProperty('chronoBonus', _this.chronoBonus))..add(DiagnosticsProperty('horn', _this.horn))..add(DiagnosticsProperty('goldenHorn', _this.goldenHorn))..add(DiagnosticsProperty('militaryBandF', _this.militaryBandF))..add(DiagnosticsProperty('orcBand', _this.orcBand))..add(DiagnosticsProperty('devilHornSkip', _this.devilHornSkip))..add(DiagnosticsProperty('fabTime', _this.fabTime))..add(DiagnosticsProperty('gabTime', _this.gabTime))..add(DiagnosticsProperty('gabBonus', _this.gabBonus))..add(DiagnosticsProperty('tabTime', _this.tabTime))..add(DiagnosticsProperty('icCooldownSkill', _this.icCooldownSkill))..add(DiagnosticsProperty('icGoldSkill', _this.icGoldSkill))..add(DiagnosticsProperty('equipWheel', _this.equipWheel))..add(DiagnosticsProperty('equipWhip', _this.equipWhip))..add(DiagnosticsProperty('seasonColony', _this.seasonColony))..add(DiagnosticsProperty('goldenTree', _this.goldenTree));
}

@override
bool operator ==(Object other) {
  final _this = this as UserData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserData&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.isDefault, _this.isDefault) || other.isDefault == _this.isDefault)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.guild, _this.guild) || other.guild == _this.guild)&&const DeepCollectionEquality().equals(other.cardIds, _this.cardIds)&&const DeepCollectionEquality().equals(other.applyFlags, _this.applyFlags)&&const DeepCollectionEquality().equals(other.textValues, _this.textValues)&&const DeepCollectionEquality().equals(other.numberValues, _this.numberValues)&&const DeepCollectionEquality().equals(other.unitGold, _this.unitGold)&&(identical(other.totalGold, _this.totalGold) || other.totalGold == _this.totalGold)&&(identical(other.wave, _this.wave) || other.wave == _this.wave)&&(identical(other.seasonWave, _this.seasonWave) || other.seasonWave == _this.seasonWave)&&(identical(other.gp, _this.gp) || other.gp == _this.gp)&&(identical(other.gpCN, _this.gpCN) || other.gpCN == _this.gpCN)&&(identical(other.onlineQuery, _this.onlineQuery) || other.onlineQuery == _this.onlineQuery)&&(identical(other.infiniteColony, _this.infiniteColony) || other.infiniteColony == _this.infiniteColony)&&(identical(other.gameSpeed, _this.gameSpeed) || other.gameSpeed == _this.gameSpeed)&&(identical(other.chronoBonus, _this.chronoBonus) || other.chronoBonus == _this.chronoBonus)&&(identical(other.horn, _this.horn) || other.horn == _this.horn)&&(identical(other.goldenHorn, _this.goldenHorn) || other.goldenHorn == _this.goldenHorn)&&(identical(other.militaryBandF, _this.militaryBandF) || other.militaryBandF == _this.militaryBandF)&&(identical(other.orcBand, _this.orcBand) || other.orcBand == _this.orcBand)&&(identical(other.devilHornSkip, _this.devilHornSkip) || other.devilHornSkip == _this.devilHornSkip)&&(identical(other.fabTime, _this.fabTime) || other.fabTime == _this.fabTime)&&(identical(other.gabTime, _this.gabTime) || other.gabTime == _this.gabTime)&&(identical(other.gabBonus, _this.gabBonus) || other.gabBonus == _this.gabBonus)&&(identical(other.tabTime, _this.tabTime) || other.tabTime == _this.tabTime)&&(identical(other.icCooldownSkill, _this.icCooldownSkill) || other.icCooldownSkill == _this.icCooldownSkill)&&(identical(other.icGoldSkill, _this.icGoldSkill) || other.icGoldSkill == _this.icGoldSkill)&&(identical(other.equipWheel, _this.equipWheel) || other.equipWheel == _this.equipWheel)&&(identical(other.equipWhip, _this.equipWhip) || other.equipWhip == _this.equipWhip)&&(identical(other.seasonColony, _this.seasonColony) || other.seasonColony == _this.seasonColony)&&(identical(other.goldenTree, _this.goldenTree) || other.goldenTree == _this.goldenTree));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserData;
  return Object.hashAll([runtimeType,_this.username,_this.isDefault,_this.version,_this.guild,const DeepCollectionEquality().hash(_this.cardIds),const DeepCollectionEquality().hash(_this.applyFlags),const DeepCollectionEquality().hash(_this.textValues),const DeepCollectionEquality().hash(_this.numberValues),const DeepCollectionEquality().hash(_this.unitGold),_this.totalGold,_this.wave,_this.seasonWave,_this.gp,_this.gpCN,_this.onlineQuery,_this.infiniteColony,_this.gameSpeed,_this.chronoBonus,_this.horn,_this.goldenHorn,_this.militaryBandF,_this.orcBand,_this.devilHornSkip,_this.fabTime,_this.gabTime,_this.gabBonus,_this.tabTime,_this.icCooldownSkill,_this.icGoldSkill,_this.equipWheel,_this.equipWhip,_this.seasonColony,_this.goldenTree]);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as UserData;
  return 'UserData(username: ${_this.username}, isDefault: ${_this.isDefault}, version: ${_this.version}, guild: ${_this.guild}, cardIds: ${_this.cardIds}, applyFlags: ${_this.applyFlags}, textValues: ${_this.textValues}, numberValues: ${_this.numberValues}, unitGold: ${_this.unitGold}, totalGold: ${_this.totalGold}, wave: ${_this.wave}, seasonWave: ${_this.seasonWave}, gp: ${_this.gp}, gpCN: ${_this.gpCN}, onlineQuery: ${_this.onlineQuery}, infiniteColony: ${_this.infiniteColony}, gameSpeed: ${_this.gameSpeed}, chronoBonus: ${_this.chronoBonus}, horn: ${_this.horn}, goldenHorn: ${_this.goldenHorn}, militaryBandF: ${_this.militaryBandF}, orcBand: ${_this.orcBand}, devilHornSkip: ${_this.devilHornSkip}, fabTime: ${_this.fabTime}, gabTime: ${_this.gabTime}, gabBonus: ${_this.gabBonus}, tabTime: ${_this.tabTime}, icCooldownSkill: ${_this.icCooldownSkill}, icGoldSkill: ${_this.icGoldSkill}, equipWheel: ${_this.equipWheel}, equipWhip: ${_this.equipWhip}, seasonColony: ${_this.seasonColony}, goldenTree: ${_this.goldenTree})';
}


}

/// @nodoc
abstract mixin class $UserDataCopyWith<$Res>  {
  factory $UserDataCopyWith(UserData value, $Res Function(UserData) _then) = _$UserDataCopyWithImpl;
@useResult
$Res call({
 String username, bool isDefault, int version, String guild, List<int> cardIds, Map<int, bool> applyFlags, Map<int, String> textValues, Map<int, String> numberValues, Map<int, double> unitGold, double totalGold, int wave, int seasonWave, double gp, double gpCN, bool onlineQuery, int infiniteColony,@JsonKey(unknownEnumValue: GameSpeed.x2) GameSpeed gameSpeed,@JsonKey(unknownEnumValue: ChronoBonus.white) ChronoBonus chronoBonus, bool horn, bool goldenHorn, bool militaryBandF, bool orcBand,@JsonKey(unknownEnumValue: DevilHornSkip.none) DevilHornSkip devilHornSkip, double fabTime, double gabTime, double gabBonus, double tabTime, int icCooldownSkill, int icGoldSkill, bool equipWheel, bool equipWhip, bool seasonColony, bool goldenTree
});




}
/// @nodoc
class _$UserDataCopyWithImpl<$Res>
    implements $UserDataCopyWith<$Res> {
  _$UserDataCopyWithImpl(this._self, this._then);

  final UserData _self;
  final $Res Function(UserData) _then;

/// Create a copy of UserData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? username = null,Object? isDefault = null,Object? version = null,Object? guild = null,Object? cardIds = null,Object? applyFlags = null,Object? textValues = null,Object? numberValues = null,Object? unitGold = null,Object? totalGold = null,Object? wave = null,Object? seasonWave = null,Object? gp = null,Object? gpCN = null,Object? onlineQuery = null,Object? infiniteColony = null,Object? gameSpeed = null,Object? chronoBonus = null,Object? horn = null,Object? goldenHorn = null,Object? militaryBandF = null,Object? orcBand = null,Object? devilHornSkip = null,Object? fabTime = null,Object? gabTime = null,Object? gabBonus = null,Object? tabTime = null,Object? icCooldownSkill = null,Object? icGoldSkill = null,Object? equipWheel = null,Object? equipWhip = null,Object? seasonColony = null,Object? goldenTree = null,}) {
  return _then(UserData(
username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,guild: null == guild ? _self.guild : guild // ignore: cast_nullable_to_non_nullable
as String,cardIds: null == cardIds ? _self.cardIds : cardIds // ignore: cast_nullable_to_non_nullable
as List<int>,applyFlags: null == applyFlags ? _self.applyFlags : applyFlags // ignore: cast_nullable_to_non_nullable
as Map<int, bool>,textValues: null == textValues ? _self.textValues : textValues // ignore: cast_nullable_to_non_nullable
as Map<int, String>,numberValues: null == numberValues ? _self.numberValues : numberValues // ignore: cast_nullable_to_non_nullable
as Map<int, String>,unitGold: null == unitGold ? _self.unitGold : unitGold // ignore: cast_nullable_to_non_nullable
as Map<int, double>,totalGold: null == totalGold ? _self.totalGold : totalGold // ignore: cast_nullable_to_non_nullable
as double,wave: null == wave ? _self.wave : wave // ignore: cast_nullable_to_non_nullable
as int,seasonWave: null == seasonWave ? _self.seasonWave : seasonWave // ignore: cast_nullable_to_non_nullable
as int,gp: null == gp ? _self.gp : gp // ignore: cast_nullable_to_non_nullable
as double,gpCN: null == gpCN ? _self.gpCN : gpCN // ignore: cast_nullable_to_non_nullable
as double,onlineQuery: null == onlineQuery ? _self.onlineQuery : onlineQuery // ignore: cast_nullable_to_non_nullable
as bool,infiniteColony: null == infiniteColony ? _self.infiniteColony : infiniteColony // ignore: cast_nullable_to_non_nullable
as int,gameSpeed: null == gameSpeed ? _self.gameSpeed : gameSpeed // ignore: cast_nullable_to_non_nullable
as GameSpeed,chronoBonus: null == chronoBonus ? _self.chronoBonus : chronoBonus // ignore: cast_nullable_to_non_nullable
as ChronoBonus,horn: null == horn ? _self.horn : horn // ignore: cast_nullable_to_non_nullable
as bool,goldenHorn: null == goldenHorn ? _self.goldenHorn : goldenHorn // ignore: cast_nullable_to_non_nullable
as bool,militaryBandF: null == militaryBandF ? _self.militaryBandF : militaryBandF // ignore: cast_nullable_to_non_nullable
as bool,orcBand: null == orcBand ? _self.orcBand : orcBand // ignore: cast_nullable_to_non_nullable
as bool,devilHornSkip: null == devilHornSkip ? _self.devilHornSkip : devilHornSkip // ignore: cast_nullable_to_non_nullable
as DevilHornSkip,fabTime: null == fabTime ? _self.fabTime : fabTime // ignore: cast_nullable_to_non_nullable
as double,gabTime: null == gabTime ? _self.gabTime : gabTime // ignore: cast_nullable_to_non_nullable
as double,gabBonus: null == gabBonus ? _self.gabBonus : gabBonus // ignore: cast_nullable_to_non_nullable
as double,tabTime: null == tabTime ? _self.tabTime : tabTime // ignore: cast_nullable_to_non_nullable
as double,icCooldownSkill: null == icCooldownSkill ? _self.icCooldownSkill : icCooldownSkill // ignore: cast_nullable_to_non_nullable
as int,icGoldSkill: null == icGoldSkill ? _self.icGoldSkill : icGoldSkill // ignore: cast_nullable_to_non_nullable
as int,equipWheel: null == equipWheel ? _self.equipWheel : equipWheel // ignore: cast_nullable_to_non_nullable
as bool,equipWhip: null == equipWhip ? _self.equipWhip : equipWhip // ignore: cast_nullable_to_non_nullable
as bool,seasonColony: null == seasonColony ? _self.seasonColony : seasonColony // ignore: cast_nullable_to_non_nullable
as bool,goldenTree: null == goldenTree ? _self.goldenTree : goldenTree // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [UserData].
extension UserDataPatterns on UserData {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserData() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserData value)  $default,){
final _that = this;
switch (_that) {
case _UserData():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserData value)?  $default,){
final _that = this;
switch (_that) {
case _UserData() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String username,  bool isDefault,  int version,  String guild,  List<int> cardIds,  Map<int, bool> applyFlags,  Map<int, String> textValues,  Map<int, String> numberValues,  Map<int, double> unitGold,  double totalGold,  int wave,  int seasonWave,  double gp,  double gpCN,  bool onlineQuery,  int infiniteColony, @JsonKey(unknownEnumValue: GameSpeed.x2)  GameSpeed gameSpeed, @JsonKey(unknownEnumValue: ChronoBonus.white)  ChronoBonus chronoBonus,  bool horn,  bool goldenHorn,  bool militaryBandF,  bool orcBand, @JsonKey(unknownEnumValue: DevilHornSkip.none)  DevilHornSkip devilHornSkip,  double fabTime,  double gabTime,  double gabBonus,  double tabTime,  int icCooldownSkill,  int icGoldSkill,  bool equipWheel,  bool equipWhip,  bool seasonColony,  bool goldenTree)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserData() when $default != null:
return $default(_that.username,_that.isDefault,_that.version,_that.guild,_that.cardIds,_that.applyFlags,_that.textValues,_that.numberValues,_that.unitGold,_that.totalGold,_that.wave,_that.seasonWave,_that.gp,_that.gpCN,_that.onlineQuery,_that.infiniteColony,_that.gameSpeed,_that.chronoBonus,_that.horn,_that.goldenHorn,_that.militaryBandF,_that.orcBand,_that.devilHornSkip,_that.fabTime,_that.gabTime,_that.gabBonus,_that.tabTime,_that.icCooldownSkill,_that.icGoldSkill,_that.equipWheel,_that.equipWhip,_that.seasonColony,_that.goldenTree);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String username,  bool isDefault,  int version,  String guild,  List<int> cardIds,  Map<int, bool> applyFlags,  Map<int, String> textValues,  Map<int, String> numberValues,  Map<int, double> unitGold,  double totalGold,  int wave,  int seasonWave,  double gp,  double gpCN,  bool onlineQuery,  int infiniteColony, @JsonKey(unknownEnumValue: GameSpeed.x2)  GameSpeed gameSpeed, @JsonKey(unknownEnumValue: ChronoBonus.white)  ChronoBonus chronoBonus,  bool horn,  bool goldenHorn,  bool militaryBandF,  bool orcBand, @JsonKey(unknownEnumValue: DevilHornSkip.none)  DevilHornSkip devilHornSkip,  double fabTime,  double gabTime,  double gabBonus,  double tabTime,  int icCooldownSkill,  int icGoldSkill,  bool equipWheel,  bool equipWhip,  bool seasonColony,  bool goldenTree)  $default,) {final _that = this;
switch (_that) {
case _UserData():
return $default(_that.username,_that.isDefault,_that.version,_that.guild,_that.cardIds,_that.applyFlags,_that.textValues,_that.numberValues,_that.unitGold,_that.totalGold,_that.wave,_that.seasonWave,_that.gp,_that.gpCN,_that.onlineQuery,_that.infiniteColony,_that.gameSpeed,_that.chronoBonus,_that.horn,_that.goldenHorn,_that.militaryBandF,_that.orcBand,_that.devilHornSkip,_that.fabTime,_that.gabTime,_that.gabBonus,_that.tabTime,_that.icCooldownSkill,_that.icGoldSkill,_that.equipWheel,_that.equipWhip,_that.seasonColony,_that.goldenTree);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String username,  bool isDefault,  int version,  String guild,  List<int> cardIds,  Map<int, bool> applyFlags,  Map<int, String> textValues,  Map<int, String> numberValues,  Map<int, double> unitGold,  double totalGold,  int wave,  int seasonWave,  double gp,  double gpCN,  bool onlineQuery,  int infiniteColony, @JsonKey(unknownEnumValue: GameSpeed.x2)  GameSpeed gameSpeed, @JsonKey(unknownEnumValue: ChronoBonus.white)  ChronoBonus chronoBonus,  bool horn,  bool goldenHorn,  bool militaryBandF,  bool orcBand, @JsonKey(unknownEnumValue: DevilHornSkip.none)  DevilHornSkip devilHornSkip,  double fabTime,  double gabTime,  double gabBonus,  double tabTime,  int icCooldownSkill,  int icGoldSkill,  bool equipWheel,  bool equipWhip,  bool seasonColony,  bool goldenTree)?  $default,) {final _that = this;
switch (_that) {
case _UserData() when $default != null:
return $default(_that.username,_that.isDefault,_that.version,_that.guild,_that.cardIds,_that.applyFlags,_that.textValues,_that.numberValues,_that.unitGold,_that.totalGold,_that.wave,_that.seasonWave,_that.gp,_that.gpCN,_that.onlineQuery,_that.infiniteColony,_that.gameSpeed,_that.chronoBonus,_that.horn,_that.goldenHorn,_that.militaryBandF,_that.orcBand,_that.devilHornSkip,_that.fabTime,_that.gabTime,_that.gabBonus,_that.tabTime,_that.icCooldownSkill,_that.icGoldSkill,_that.equipWheel,_that.equipWhip,_that.seasonColony,_that.goldenTree);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserData with DiagnosticableTreeMixin implements UserData {
  const _UserData({required this.username, this.isDefault = false, this.version = UserData.currentVersion, this.guild = '',  List<int> cardIds = const [1, 2],  Map<int, bool> applyFlags = const {1 : true, 2 : true},  Map<int, String> textValues = const <int, String>{},  Map<int, String> numberValues = const <int, String>{},  Map<int, double> unitGold = const <int, double>{}, this.totalGold = 0.0, this.wave = 1, this.seasonWave = 0, this.gp = 0.0, this.gpCN = 0.0, this.onlineQuery = false, this.infiniteColony = 0, @JsonKey(unknownEnumValue: GameSpeed.x2) this.gameSpeed = GameSpeed.x2, @JsonKey(unknownEnumValue: ChronoBonus.white) this.chronoBonus = ChronoBonus.white, this.horn = false, this.goldenHorn = false, this.militaryBandF = false, this.orcBand = true, @JsonKey(unknownEnumValue: DevilHornSkip.none) this.devilHornSkip = DevilHornSkip.none, this.fabTime = 0.0, this.gabTime = 24.0, this.gabBonus = 0.0, this.tabTime = 0.0, this.icCooldownSkill = 0, this.icGoldSkill = 0, this.equipWheel = false, this.equipWhip = false, this.seasonColony = false, this.goldenTree = false}): _cardIds = cardIds,_applyFlags = applyFlags,_textValues = textValues,_numberValues = numberValues,_unitGold = unitGold;
  factory _UserData.fromJson(Map<String, dynamic> json) => _$UserDataFromJson(json);

@override final  String username;
@override@JsonKey() final  bool isDefault;
@override@JsonKey() final  int version;
@override@JsonKey() final  String guild;
 final  List<int> _cardIds;
@override@JsonKey() List<int> get cardIds {
  if (_cardIds is EqualUnmodifiableListView) return _cardIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cardIds);
}

 final  Map<int, bool> _applyFlags;
@override@JsonKey() Map<int, bool> get applyFlags {
  if (_applyFlags is EqualUnmodifiableMapView) return _applyFlags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_applyFlags);
}

 final  Map<int, String> _textValues;
@override@JsonKey() Map<int, String> get textValues {
  if (_textValues is EqualUnmodifiableMapView) return _textValues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_textValues);
}

 final  Map<int, String> _numberValues;
@override@JsonKey() Map<int, String> get numberValues {
  if (_numberValues is EqualUnmodifiableMapView) return _numberValues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_numberValues);
}

 final  Map<int, double> _unitGold;
@override@JsonKey() Map<int, double> get unitGold {
  if (_unitGold is EqualUnmodifiableMapView) return _unitGold;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_unitGold);
}

@override@JsonKey() final  double totalGold;
@override@JsonKey() final  int wave;
@override@JsonKey() final  int seasonWave;
@override@JsonKey() final  double gp;
@override@JsonKey() final  double gpCN;
@override@JsonKey() final  bool onlineQuery;
@override@JsonKey() final  int infiniteColony;
@override@JsonKey(unknownEnumValue: GameSpeed.x2) final  GameSpeed gameSpeed;
@override@JsonKey(unknownEnumValue: ChronoBonus.white) final  ChronoBonus chronoBonus;
@override@JsonKey() final  bool horn;
@override@JsonKey() final  bool goldenHorn;
@override@JsonKey() final  bool militaryBandF;
@override@JsonKey() final  bool orcBand;
@override@JsonKey(unknownEnumValue: DevilHornSkip.none) final  DevilHornSkip devilHornSkip;
@override@JsonKey() final  double fabTime;
@override@JsonKey() final  double gabTime;
@override@JsonKey() final  double gabBonus;
@override@JsonKey() final  double tabTime;
@override@JsonKey() final  int icCooldownSkill;
@override@JsonKey() final  int icGoldSkill;
@override@JsonKey() final  bool equipWheel;
@override@JsonKey() final  bool equipWhip;
@override@JsonKey() final  bool seasonColony;
@override@JsonKey() final  bool goldenTree;

/// Create a copy of UserData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserDataCopyWith<_UserData> get copyWith => __$UserDataCopyWithImpl<_UserData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserDataToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'UserData'))
    ..add(DiagnosticsProperty('username', username))..add(DiagnosticsProperty('isDefault', isDefault))..add(DiagnosticsProperty('version', version))..add(DiagnosticsProperty('guild', guild))..add(DiagnosticsProperty('cardIds', cardIds))..add(DiagnosticsProperty('applyFlags', applyFlags))..add(DiagnosticsProperty('textValues', textValues))..add(DiagnosticsProperty('numberValues', numberValues))..add(DiagnosticsProperty('unitGold', unitGold))..add(DiagnosticsProperty('totalGold', totalGold))..add(DiagnosticsProperty('wave', wave))..add(DiagnosticsProperty('seasonWave', seasonWave))..add(DiagnosticsProperty('gp', gp))..add(DiagnosticsProperty('gpCN', gpCN))..add(DiagnosticsProperty('onlineQuery', onlineQuery))..add(DiagnosticsProperty('infiniteColony', infiniteColony))..add(DiagnosticsProperty('gameSpeed', gameSpeed))..add(DiagnosticsProperty('chronoBonus', chronoBonus))..add(DiagnosticsProperty('horn', horn))..add(DiagnosticsProperty('goldenHorn', goldenHorn))..add(DiagnosticsProperty('militaryBandF', militaryBandF))..add(DiagnosticsProperty('orcBand', orcBand))..add(DiagnosticsProperty('devilHornSkip', devilHornSkip))..add(DiagnosticsProperty('fabTime', fabTime))..add(DiagnosticsProperty('gabTime', gabTime))..add(DiagnosticsProperty('gabBonus', gabBonus))..add(DiagnosticsProperty('tabTime', tabTime))..add(DiagnosticsProperty('icCooldownSkill', icCooldownSkill))..add(DiagnosticsProperty('icGoldSkill', icGoldSkill))..add(DiagnosticsProperty('equipWheel', equipWheel))..add(DiagnosticsProperty('equipWhip', equipWhip))..add(DiagnosticsProperty('seasonColony', seasonColony))..add(DiagnosticsProperty('goldenTree', goldenTree));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserData&&(identical(other.username, username) || other.username == username)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.version, version) || other.version == version)&&(identical(other.guild, guild) || other.guild == guild)&&const DeepCollectionEquality().equals(other.cardIds, _cardIds)&&const DeepCollectionEquality().equals(other.applyFlags, _applyFlags)&&const DeepCollectionEquality().equals(other.textValues, _textValues)&&const DeepCollectionEquality().equals(other.numberValues, _numberValues)&&const DeepCollectionEquality().equals(other.unitGold, _unitGold)&&(identical(other.totalGold, totalGold) || other.totalGold == totalGold)&&(identical(other.wave, wave) || other.wave == wave)&&(identical(other.seasonWave, seasonWave) || other.seasonWave == seasonWave)&&(identical(other.gp, gp) || other.gp == gp)&&(identical(other.gpCN, gpCN) || other.gpCN == gpCN)&&(identical(other.onlineQuery, onlineQuery) || other.onlineQuery == onlineQuery)&&(identical(other.infiniteColony, infiniteColony) || other.infiniteColony == infiniteColony)&&(identical(other.gameSpeed, gameSpeed) || other.gameSpeed == gameSpeed)&&(identical(other.chronoBonus, chronoBonus) || other.chronoBonus == chronoBonus)&&(identical(other.horn, horn) || other.horn == horn)&&(identical(other.goldenHorn, goldenHorn) || other.goldenHorn == goldenHorn)&&(identical(other.militaryBandF, militaryBandF) || other.militaryBandF == militaryBandF)&&(identical(other.orcBand, orcBand) || other.orcBand == orcBand)&&(identical(other.devilHornSkip, devilHornSkip) || other.devilHornSkip == devilHornSkip)&&(identical(other.fabTime, fabTime) || other.fabTime == fabTime)&&(identical(other.gabTime, gabTime) || other.gabTime == gabTime)&&(identical(other.gabBonus, gabBonus) || other.gabBonus == gabBonus)&&(identical(other.tabTime, tabTime) || other.tabTime == tabTime)&&(identical(other.icCooldownSkill, icCooldownSkill) || other.icCooldownSkill == icCooldownSkill)&&(identical(other.icGoldSkill, icGoldSkill) || other.icGoldSkill == icGoldSkill)&&(identical(other.equipWheel, equipWheel) || other.equipWheel == equipWheel)&&(identical(other.equipWhip, equipWhip) || other.equipWhip == equipWhip)&&(identical(other.seasonColony, seasonColony) || other.seasonColony == seasonColony)&&(identical(other.goldenTree, goldenTree) || other.goldenTree == goldenTree));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,username,isDefault,version,guild,const DeepCollectionEquality().hash(_cardIds),const DeepCollectionEquality().hash(_applyFlags),const DeepCollectionEquality().hash(_textValues),const DeepCollectionEquality().hash(_numberValues),const DeepCollectionEquality().hash(_unitGold),totalGold,wave,seasonWave,gp,gpCN,onlineQuery,infiniteColony,gameSpeed,chronoBonus,horn,goldenHorn,militaryBandF,orcBand,devilHornSkip,fabTime,gabTime,gabBonus,tabTime,icCooldownSkill,icGoldSkill,equipWheel,equipWhip,seasonColony,goldenTree]);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'UserData(username: $username, isDefault: $isDefault, version: $version, guild: $guild, cardIds: $cardIds, applyFlags: $applyFlags, textValues: $textValues, numberValues: $numberValues, unitGold: $unitGold, totalGold: $totalGold, wave: $wave, seasonWave: $seasonWave, gp: $gp, gpCN: $gpCN, onlineQuery: $onlineQuery, infiniteColony: $infiniteColony, gameSpeed: $gameSpeed, chronoBonus: $chronoBonus, horn: $horn, goldenHorn: $goldenHorn, militaryBandF: $militaryBandF, orcBand: $orcBand, devilHornSkip: $devilHornSkip, fabTime: $fabTime, gabTime: $gabTime, gabBonus: $gabBonus, tabTime: $tabTime, icCooldownSkill: $icCooldownSkill, icGoldSkill: $icGoldSkill, equipWheel: $equipWheel, equipWhip: $equipWhip, seasonColony: $seasonColony, goldenTree: $goldenTree)';
}


}

/// @nodoc
abstract mixin class _$UserDataCopyWith<$Res> implements $UserDataCopyWith<$Res> {
  factory _$UserDataCopyWith(_UserData value, $Res Function(_UserData) _then) = __$UserDataCopyWithImpl;
@override @useResult
$Res call({
 String username, bool isDefault, int version, String guild, List<int> cardIds, Map<int, bool> applyFlags, Map<int, String> textValues, Map<int, String> numberValues, Map<int, double> unitGold, double totalGold, int wave, int seasonWave, double gp, double gpCN, bool onlineQuery, int infiniteColony,@JsonKey(unknownEnumValue: GameSpeed.x2) GameSpeed gameSpeed,@JsonKey(unknownEnumValue: ChronoBonus.white) ChronoBonus chronoBonus, bool horn, bool goldenHorn, bool militaryBandF, bool orcBand,@JsonKey(unknownEnumValue: DevilHornSkip.none) DevilHornSkip devilHornSkip, double fabTime, double gabTime, double gabBonus, double tabTime, int icCooldownSkill, int icGoldSkill, bool equipWheel, bool equipWhip, bool seasonColony, bool goldenTree
});




}
/// @nodoc
class __$UserDataCopyWithImpl<$Res>
    implements _$UserDataCopyWith<$Res> {
  __$UserDataCopyWithImpl(this._self, this._then);

  final _UserData _self;
  final $Res Function(_UserData) _then;

/// Create a copy of UserData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? username = null,Object? isDefault = null,Object? version = null,Object? guild = null,Object? cardIds = null,Object? applyFlags = null,Object? textValues = null,Object? numberValues = null,Object? unitGold = null,Object? totalGold = null,Object? wave = null,Object? seasonWave = null,Object? gp = null,Object? gpCN = null,Object? onlineQuery = null,Object? infiniteColony = null,Object? gameSpeed = null,Object? chronoBonus = null,Object? horn = null,Object? goldenHorn = null,Object? militaryBandF = null,Object? orcBand = null,Object? devilHornSkip = null,Object? fabTime = null,Object? gabTime = null,Object? gabBonus = null,Object? tabTime = null,Object? icCooldownSkill = null,Object? icGoldSkill = null,Object? equipWheel = null,Object? equipWhip = null,Object? seasonColony = null,Object? goldenTree = null,}) {
  return _then(_UserData(
username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,guild: null == guild ? _self.guild : guild // ignore: cast_nullable_to_non_nullable
as String,cardIds: null == cardIds ? _self._cardIds : cardIds // ignore: cast_nullable_to_non_nullable
as List<int>,applyFlags: null == applyFlags ? _self._applyFlags : applyFlags // ignore: cast_nullable_to_non_nullable
as Map<int, bool>,textValues: null == textValues ? _self._textValues : textValues // ignore: cast_nullable_to_non_nullable
as Map<int, String>,numberValues: null == numberValues ? _self._numberValues : numberValues // ignore: cast_nullable_to_non_nullable
as Map<int, String>,unitGold: null == unitGold ? _self._unitGold : unitGold // ignore: cast_nullable_to_non_nullable
as Map<int, double>,totalGold: null == totalGold ? _self.totalGold : totalGold // ignore: cast_nullable_to_non_nullable
as double,wave: null == wave ? _self.wave : wave // ignore: cast_nullable_to_non_nullable
as int,seasonWave: null == seasonWave ? _self.seasonWave : seasonWave // ignore: cast_nullable_to_non_nullable
as int,gp: null == gp ? _self.gp : gp // ignore: cast_nullable_to_non_nullable
as double,gpCN: null == gpCN ? _self.gpCN : gpCN // ignore: cast_nullable_to_non_nullable
as double,onlineQuery: null == onlineQuery ? _self.onlineQuery : onlineQuery // ignore: cast_nullable_to_non_nullable
as bool,infiniteColony: null == infiniteColony ? _self.infiniteColony : infiniteColony // ignore: cast_nullable_to_non_nullable
as int,gameSpeed: null == gameSpeed ? _self.gameSpeed : gameSpeed // ignore: cast_nullable_to_non_nullable
as GameSpeed,chronoBonus: null == chronoBonus ? _self.chronoBonus : chronoBonus // ignore: cast_nullable_to_non_nullable
as ChronoBonus,horn: null == horn ? _self.horn : horn // ignore: cast_nullable_to_non_nullable
as bool,goldenHorn: null == goldenHorn ? _self.goldenHorn : goldenHorn // ignore: cast_nullable_to_non_nullable
as bool,militaryBandF: null == militaryBandF ? _self.militaryBandF : militaryBandF // ignore: cast_nullable_to_non_nullable
as bool,orcBand: null == orcBand ? _self.orcBand : orcBand // ignore: cast_nullable_to_non_nullable
as bool,devilHornSkip: null == devilHornSkip ? _self.devilHornSkip : devilHornSkip // ignore: cast_nullable_to_non_nullable
as DevilHornSkip,fabTime: null == fabTime ? _self.fabTime : fabTime // ignore: cast_nullable_to_non_nullable
as double,gabTime: null == gabTime ? _self.gabTime : gabTime // ignore: cast_nullable_to_non_nullable
as double,gabBonus: null == gabBonus ? _self.gabBonus : gabBonus // ignore: cast_nullable_to_non_nullable
as double,tabTime: null == tabTime ? _self.tabTime : tabTime // ignore: cast_nullable_to_non_nullable
as double,icCooldownSkill: null == icCooldownSkill ? _self.icCooldownSkill : icCooldownSkill // ignore: cast_nullable_to_non_nullable
as int,icGoldSkill: null == icGoldSkill ? _self.icGoldSkill : icGoldSkill // ignore: cast_nullable_to_non_nullable
as int,equipWheel: null == equipWheel ? _self.equipWheel : equipWheel // ignore: cast_nullable_to_non_nullable
as bool,equipWhip: null == equipWhip ? _self.equipWhip : equipWhip // ignore: cast_nullable_to_non_nullable
as bool,seasonColony: null == seasonColony ? _self.seasonColony : seasonColony // ignore: cast_nullable_to_non_nullable
as bool,goldenTree: null == goldenTree ? _self.goldenTree : goldenTree // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
