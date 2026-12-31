// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_data_selectors.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 当前用户的完整数据

@ProviderFor(currentUser)
final currentUserProvider = CurrentUserProvider._();

/// 当前用户的完整数据

final class CurrentUserProvider
    extends $FunctionalProvider<UserData, UserData, UserData>
    with $Provider<UserData> {
  /// 当前用户的完整数据
  CurrentUserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserHash();

  @$internal
  @override
  $ProviderElement<UserData> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UserData create(Ref ref) {
    return currentUser(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UserData value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UserData>(value),
    );
  }
}

String _$currentUserHash() => r'8e5ed019ddbb49a96d6f72cdb73bcfcd9e5ca654';

@ProviderFor(currentUserId)
final currentUserIdProvider = CurrentUserIdProvider._();

final class CurrentUserIdProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  CurrentUserIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserIdHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return currentUserId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$currentUserIdHash() => r'883c591e0585d722345f2e79c44a7f43bc769ce0';

@ProviderFor(currentUsername)
final currentUsernameProvider = CurrentUsernameProvider._();

final class CurrentUsernameProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  CurrentUsernameProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUsernameProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUsernameHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return currentUsername(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$currentUsernameHash() => r'c8f2cb986d21f81ff78f598cdcdadbb43207c846';

@ProviderFor(currentUserGuild)
final currentUserGuildProvider = CurrentUserGuildProvider._();

final class CurrentUserGuildProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  CurrentUserGuildProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserGuildProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserGuildHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return currentUserGuild(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$currentUserGuildHash() => r'281c93e7dbf8a28b86e389a5dba0a62c2fb5f5d1';

/// 当前用户「上次在线」展示串

@ProviderFor(currentUserLastOnline)
final currentUserLastOnlineProvider = CurrentUserLastOnlineProvider._();

/// 当前用户「上次在线」展示串

final class CurrentUserLastOnlineProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// 当前用户「上次在线」展示串
  CurrentUserLastOnlineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserLastOnlineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserLastOnlineHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return currentUserLastOnline(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$currentUserLastOnlineHash() =>
    r'5281da517e6402da82c5cea592f5e6a813f177bf';

/// 当前用户的卡片顺序

@ProviderFor(currentUserCardIds)
final currentUserCardIdsProvider = CurrentUserCardIdsProvider._();

/// 当前用户的卡片顺序

final class CurrentUserCardIdsProvider
    extends $FunctionalProvider<List<int>, List<int>, List<int>>
    with $Provider<List<int>> {
  /// 当前用户的卡片顺序
  CurrentUserCardIdsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserCardIdsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserCardIdsHash();

  @$internal
  @override
  $ProviderElement<List<int>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<int> create(Ref ref) {
    return currentUserCardIds(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<int>>(value),
    );
  }
}

String _$currentUserCardIdsHash() =>
    r'852749a594fff1bae10b5da1891fce844798c62b';

/// 当前用户总金币

@ProviderFor(currentUserTotalGold)
final currentUserTotalGoldProvider = CurrentUserTotalGoldProvider._();

/// 当前用户总金币

final class CurrentUserTotalGoldProvider
    extends $FunctionalProvider<double, double, double>
    with $Provider<double> {
  /// 当前用户总金币
  CurrentUserTotalGoldProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserTotalGoldProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserTotalGoldHash();

  @$internal
  @override
  $ProviderElement<double> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  double create(Ref ref) {
    return currentUserTotalGold(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$currentUserTotalGoldHash() =>
    r'5f10837d7a5f102d8f58f82c9dfb34cf315f18b0';

/// 当前用户真实总金币（RTotalGold）

@ProviderFor(currentUserRTotalGold)
final currentUserRTotalGoldProvider = CurrentUserRTotalGoldProvider._();

/// 当前用户真实总金币（RTotalGold）

final class CurrentUserRTotalGoldProvider
    extends $FunctionalProvider<double, double, double>
    with $Provider<double> {
  /// 当前用户真实总金币（RTotalGold）
  CurrentUserRTotalGoldProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserRTotalGoldProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserRTotalGoldHash();

  @$internal
  @override
  $ProviderElement<double> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  double create(Ref ref) {
    return currentUserRTotalGold(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$currentUserRTotalGoldHash() =>
    r'20a5a6905f7ce2029969b0a1a944cba31e51c48a';

/// 当前用户总波数

@ProviderFor(currentUserWave)
final currentUserWaveProvider = CurrentUserWaveProvider._();

/// 当前用户总波数

final class CurrentUserWaveProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// 当前用户总波数
  CurrentUserWaveProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserWaveProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserWaveHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return currentUserWave(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$currentUserWaveHash() => r'2457751844198459b66e28980697b31589e600eb';

/// 当前用户赛季波数

@ProviderFor(currentUserSeasonWave)
final currentUserSeasonWaveProvider = CurrentUserSeasonWaveProvider._();

/// 当前用户赛季波数

final class CurrentUserSeasonWaveProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// 当前用户赛季波数
  CurrentUserSeasonWaveProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserSeasonWaveProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserSeasonWaveHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return currentUserSeasonWave(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$currentUserSeasonWaveHash() =>
    r'2adeb9cec25b12f3c7c7833e7dafa28237c1db6c';

/// 当前用户金挂平均收益（%）

@ProviderFor(currentUserGabBonus)
final currentUserGabBonusProvider = CurrentUserGabBonusProvider._();

/// 当前用户金挂平均收益（%）

final class CurrentUserGabBonusProvider
    extends $FunctionalProvider<double, double, double>
    with $Provider<double> {
  /// 当前用户金挂平均收益（%）
  CurrentUserGabBonusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserGabBonusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserGabBonusHash();

  @$internal
  @override
  $ProviderElement<double> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  double create(Ref ref) {
    return currentUserGabBonus(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$currentUserGabBonusHash() =>
    r'aac0753cae9e6b7f03aebd09cefe0b214624b0f6';

/// 当前用户 GP

@ProviderFor(currentUserGp)
final currentUserGpProvider = CurrentUserGpProvider._();

/// 当前用户 GP

final class CurrentUserGpProvider
    extends $FunctionalProvider<double, double, double>
    with $Provider<double> {
  /// 当前用户 GP
  CurrentUserGpProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserGpProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserGpHash();

  @$internal
  @override
  $ProviderElement<double> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  double create(Ref ref) {
    return currentUserGp(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$currentUserGpHash() => r'6f68847289b97b970a1acafa2d94ac665ec387e1';

/// 当前用户指数

@ProviderFor(currentUserGpCn)
final currentUserGpCnProvider = CurrentUserGpCnProvider._();

/// 当前用户指数

final class CurrentUserGpCnProvider
    extends $FunctionalProvider<double, double, double>
    with $Provider<double> {
  /// 当前用户指数
  CurrentUserGpCnProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserGpCnProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserGpCnHash();

  @$internal
  @override
  $ProviderElement<double> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  double create(Ref ref) {
    return currentUserGpCn(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$currentUserGpCnHash() => r'1696dcc27f0b733c1760e355516702ba56b1a870';

@ProviderFor(applyFlag)
final applyFlagProvider = ApplyFlagFamily._();

final class ApplyFlagProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  ApplyFlagProvider._({
    required ApplyFlagFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'applyFlagProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$applyFlagHash();

  @override
  String toString() {
    return r'applyFlagProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as int;
    return applyFlag(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ApplyFlagProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$applyFlagHash() => r'f3751f4698f043f0c63730a2ce7fcb542cb44cf5';

final class ApplyFlagFamily extends $Family
    with $FunctionalFamilyOverride<bool, int> {
  ApplyFlagFamily._()
    : super(
        retry: null,
        name: r'applyFlagProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  ApplyFlagProvider call(int id) =>
      ApplyFlagProvider._(argument: id, from: this);

  @override
  String toString() => r'applyFlagProvider';
}

@ProviderFor(textValue)
final textValueProvider = TextValueFamily._();

final class TextValueProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  TextValueProvider._({
    required TextValueFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'textValueProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$textValueHash();

  @override
  String toString() {
    return r'textValueProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    final argument = this.argument as int;
    return textValue(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TextValueProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$textValueHash() => r'b5b8fcf9aa6e334c18f6aa0120f4d6e35c86d77d';

final class TextValueFamily extends $Family
    with $FunctionalFamilyOverride<String, int> {
  TextValueFamily._()
    : super(
        retry: null,
        name: r'textValueProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  TextValueProvider call(int id) =>
      TextValueProvider._(argument: id, from: this);

  @override
  String toString() => r'textValueProvider';
}

@ProviderFor(numberValue)
final numberValueProvider = NumberValueFamily._();

final class NumberValueProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  NumberValueProvider._({
    required NumberValueFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'numberValueProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$numberValueHash();

  @override
  String toString() {
    return r'numberValueProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    final argument = this.argument as int;
    return numberValue(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is NumberValueProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$numberValueHash() => r'cb17c7218e74b631afc726db5bc76eeea5265881';

final class NumberValueFamily extends $Family
    with $FunctionalFamilyOverride<String, int> {
  NumberValueFamily._()
    : super(
        retry: null,
        name: r'numberValueProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  NumberValueProvider call(int id) =>
      NumberValueProvider._(argument: id, from: this);

  @override
  String toString() => r'numberValueProvider';
}

@ProviderFor(unitGold)
final unitGoldProvider = UnitGoldFamily._();

final class UnitGoldProvider extends $FunctionalProvider<double, double, double>
    with $Provider<double> {
  UnitGoldProvider._({
    required UnitGoldFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'unitGoldProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$unitGoldHash();

  @override
  String toString() {
    return r'unitGoldProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<double> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  double create(Ref ref) {
    final argument = this.argument as int;
    return unitGold(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is UnitGoldProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$unitGoldHash() => r'3a8ffb02616d132dfd064502bbe74f77f0b2ed7a';

final class UnitGoldFamily extends $Family
    with $FunctionalFamilyOverride<double, int> {
  UnitGoldFamily._()
    : super(
        retry: null,
        name: r'unitGoldProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  UnitGoldProvider call(int id) => UnitGoldProvider._(argument: id, from: this);

  @override
  String toString() => r'unitGoldProvider';
}

/// 当前用户理论 WPH（未取整）

@ProviderFor(theoreticalWphExact)
final theoreticalWphExactProvider = TheoreticalWphExactProvider._();

/// 当前用户理论 WPH（未取整）

final class TheoreticalWphExactProvider
    extends $FunctionalProvider<double, double, double>
    with $Provider<double> {
  /// 当前用户理论 WPH（未取整）
  TheoreticalWphExactProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'theoreticalWphExactProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$theoreticalWphExactHash();

  @$internal
  @override
  $ProviderElement<double> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  double create(Ref ref) {
    return theoreticalWphExact(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double>(value),
    );
  }
}

String _$theoreticalWphExactHash() =>
    r'e4ede8821c218ab6242b1975eacdd288516ebb36';

/// 当前用户理论 WPH

@ProviderFor(theoreticalWph)
final theoreticalWphProvider = TheoreticalWphProvider._();

/// 当前用户理论 WPH

final class TheoreticalWphProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// 当前用户理论 WPH
  TheoreticalWphProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'theoreticalWphProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$theoreticalWphHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return theoreticalWph(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$theoreticalWphHash() => r'2aa03b21e89f21b915dd03ac38ffa9e60102ab89';

/// 当前用户理论 WPS（按每日活跃时长折算的 120 小时波数）

@ProviderFor(theoreticalWps)
final theoreticalWpsProvider = TheoreticalWpsProvider._();

/// 当前用户理论 WPS（按每日活跃时长折算的 120 小时波数）

final class TheoreticalWpsProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// 当前用户理论 WPS（按每日活跃时长折算的 120 小时波数）
  TheoreticalWpsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'theoreticalWpsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$theoreticalWpsHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return theoreticalWps(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$theoreticalWpsHash() => r'9a80444143b644185f6161698740fe03933b3c24';

/// 当前用户真实 WPH（RWPH）

@ProviderFor(theoreticalRwph)
final theoreticalRwphProvider = TheoreticalRwphProvider._();

/// 当前用户真实 WPH（RWPH）

final class TheoreticalRwphProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// 当前用户真实 WPH（RWPH）
  TheoreticalRwphProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'theoreticalRwphProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$theoreticalRwphHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return theoreticalRwph(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$theoreticalRwphHash() => r'a998bffc43f9e0a03b14efdc3bf704aee52f3ddd';

/// 当前用户每日收入分项

@ProviderFor(dailyIncome)
final dailyIncomeProvider = DailyIncomeProvider._();

/// 当前用户每日收入分项

final class DailyIncomeProvider
    extends
        $FunctionalProvider<
          ({double autoBattle, double colony, double other, double total}),
          ({double autoBattle, double colony, double other, double total}),
          ({double autoBattle, double colony, double other, double total})
        >
    with
        $Provider<
          ({double autoBattle, double colony, double other, double total})
        > {
  /// 当前用户每日收入分项
  DailyIncomeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyIncomeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyIncomeHash();

  @$internal
  @override
  $ProviderElement<
    ({double autoBattle, double colony, double other, double total})
  >
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  ({double autoBattle, double colony, double other, double total}) create(
    Ref ref,
  ) {
    return dailyIncome(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    ({double autoBattle, double colony, double other, double total}) value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<
            ({double autoBattle, double colony, double other, double total})
          >(value),
    );
  }
}

String _$dailyIncomeHash() => r'1fd074778b938b023e1b5d43060a0ef206ee796f';

/// 切换/重命名用户、修改公会，或数据被整体替换时变化

@ProviderFor(userReloadSignal)
final userReloadSignalProvider = UserReloadSignalProvider._();

/// 切换/重命名用户、修改公会，或数据被整体替换时变化

final class UserReloadSignalProvider
    extends
        $FunctionalProvider<
          UserReloadSignal,
          UserReloadSignal,
          UserReloadSignal
        >
    with $Provider<UserReloadSignal> {
  /// 切换/重命名用户、修改公会，或数据被整体替换时变化
  UserReloadSignalProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userReloadSignalProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userReloadSignalHash();

  @$internal
  @override
  $ProviderElement<UserReloadSignal> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UserReloadSignal create(Ref ref) {
    return userReloadSignal(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UserReloadSignal value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UserReloadSignal>(value),
    );
  }
}

String _$userReloadSignalHash() => r'dd1367e5319ea61764e08bd6e19e8bfd676414fe';
