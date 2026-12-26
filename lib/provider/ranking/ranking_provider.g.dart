// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ranking_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 榜单列表（玩家 / 公会 / 无尽），支持当前赛季与历史日期

@ProviderFor(RankingList)
final rankingListProvider = RankingListFamily._();

/// 榜单列表（玩家 / 公会 / 无尽），支持当前赛季与历史日期
final class RankingListProvider
    extends $AsyncNotifierProvider<RankingList, Object> {
  /// 榜单列表（玩家 / 公会 / 无尽），支持当前赛季与历史日期
  RankingListProvider._({
    required RankingListFamily super.from,
    required RankingQuery super.argument,
  }) : super(
         retry: null,
         name: r'rankingListProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$rankingListHash();

  @override
  String toString() {
    return r'rankingListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RankingList create() => RankingList();

  @override
  bool operator ==(Object other) {
    return other is RankingListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$rankingListHash() => r'69ef47211065ea65471c2882736395796df3a467';

/// 榜单列表（玩家 / 公会 / 无尽），支持当前赛季与历史日期

final class RankingListFamily extends $Family
    with
        $ClassFamilyOverride<
          RankingList,
          AsyncValue<Object>,
          Object,
          FutureOr<Object>,
          RankingQuery
        > {
  RankingListFamily._()
    : super(
        retry: null,
        name: r'rankingListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// 榜单列表（玩家 / 公会 / 无尽），支持当前赛季与历史日期

  RankingListProvider call(RankingQuery query) =>
      RankingListProvider._(argument: query, from: this);

  @override
  String toString() => r'rankingListProvider';
}

/// 榜单列表（玩家 / 公会 / 无尽），支持当前赛季与历史日期

abstract class _$RankingList extends $AsyncNotifier<Object> {
  late final _$args = ref.$arg as RankingQuery;
  RankingQuery get query => _$args;

  FutureOr<Object> build(RankingQuery query);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Object>, Object>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Object>, Object>,
              AsyncValue<Object>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// 公会成员详情，支持当前赛季与历史日期

@ProviderFor(GuildDetail)
final guildDetailProvider = GuildDetailFamily._();

/// 公会成员详情，支持当前赛季与历史日期
final class GuildDetailProvider
    extends $AsyncNotifierProvider<GuildDetail, Object> {
  /// 公会成员详情，支持当前赛季与历史日期
  GuildDetailProvider._({
    required GuildDetailFamily super.from,
    required GuildDetailQuery super.argument,
  }) : super(
         retry: null,
         name: r'guildDetailProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$guildDetailHash();

  @override
  String toString() {
    return r'guildDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  GuildDetail create() => GuildDetail();

  @override
  bool operator ==(Object other) {
    return other is GuildDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$guildDetailHash() => r'4ac9d3ae6cbe7a4227fcbbfaa481e74cc9798724';

/// 公会成员详情，支持当前赛季与历史日期

final class GuildDetailFamily extends $Family
    with
        $ClassFamilyOverride<
          GuildDetail,
          AsyncValue<Object>,
          Object,
          FutureOr<Object>,
          GuildDetailQuery
        > {
  GuildDetailFamily._()
    : super(
        retry: null,
        name: r'guildDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// 公会成员详情，支持当前赛季与历史日期

  GuildDetailProvider call(GuildDetailQuery query) =>
      GuildDetailProvider._(argument: query, from: this);

  @override
  String toString() => r'guildDetailProvider';
}

/// 公会成员详情，支持当前赛季与历史日期

abstract class _$GuildDetail extends $AsyncNotifier<Object> {
  late final _$args = ref.$arg as GuildDetailQuery;
  GuildDetailQuery get query => _$args;

  FutureOr<Object> build(GuildDetailQuery query);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Object>, Object>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Object>, Object>,
              AsyncValue<Object>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
