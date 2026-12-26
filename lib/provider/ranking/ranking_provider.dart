/// 榜单/公会详情的 Riverpod 数据层：缓存、去重与刷新都在 provider 内完成
library;

import 'dart:async';

import 'package:grow_castle_calculator_next/core/service/api.dart';
import 'package:grow_castle_calculator_next/core/src/ranking/ranking_kind.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ranking_provider.g.dart';

/// 榜单缓存有效期
const Duration rankingTtl = Duration(minutes: 15);

bool _sameDay(DateTime? a, DateTime? b) =>
    a == null
        ? b == null
        : b != null && a.year == b.year && a.month == b.month && a.day == b.day;

/// 榜单查询：[date] 为 null 表示当前赛季
class RankingQuery {
  const RankingQuery(this.kind, {this.date});

  final RankingKind kind;
  final DateTime? date;

  @override
  bool operator ==(Object other) =>
      other is RankingQuery && other.kind == kind && _sameDay(other.date, date);

  @override
  int get hashCode => Object.hash(kind, date?.year, date?.month, date?.day);
}

/// 公会详情查询：[date] 为 null 表示当前赛季
class GuildDetailQuery {
  GuildDetailQuery(String guildName, {this.date}) : guildName = guildName.trim();

  final String guildName;
  final DateTime? date;

  @override
  bool operator ==(Object other) =>
      other is GuildDetailQuery &&
      other.guildName == guildName &&
      _sameDay(other.date, date);

  @override
  int get hashCode =>
      Object.hash(guildName, date?.year, date?.month, date?.day);
}

/// 保存旧数据直到新结果返回、失败时保留旧数据并记录更新时间的通用逻辑
mixin _RankingFetch {
  DateTime? _updatedAt;
  Future<Object>? _inFlight;

  Future<Object> fetchRanking();
  void applyResult(Object result);
  Object? get currentValue;

  bool get isStale =>
      _updatedAt == null ||
      DateTime.now().difference(_updatedAt!) > rankingTtl;

  Future<Object> runInitial() {
    final future = _run();
    _inFlight = future;
    future.whenComplete(() {
      if (identical(_inFlight, future)) _inFlight = null;
    });
    return future;
  }

  Future<Object> _run() async {
    final result = await fetchRanking();
    if (result is! QueryError) {
      _updatedAt = DateTime.now();
    }
    return result;
  }

  /// 重新拉取；已有数据时保留旧值直到新结果返回，失败时也保留旧数据
  Future<Object> refresh() {
    final pending = _inFlight;
    if (pending != null) return pending;
    final future = _run();
    _inFlight = future;
    future.then((result) {
      final previous = currentValue;
      // 刷新失败时保留已有内容，由调用方提示失败
      if (result is QueryError &&
          previous is SeasonQueryResult<Object?> &&
          previous.items.isNotEmpty) {
        return;
      }
      applyResult(result);
    }, onError: (_, _) {});
    future.whenComplete(() {
      if (identical(_inFlight, future)) _inFlight = null;
    });
    return future;
  }

  /// 过期（或无数据）时刷新，否则直接返回当前值
  Future<Object> refreshIfStale() {
    final value = currentValue;
    if (value != null && !isStale) return Future.value(value);
    return refresh();
  }
}

/// 榜单列表（玩家 / 公会 / 无尽），支持当前赛季与历史日期
@Riverpod(keepAlive: true)
class RankingList extends _$RankingList with _RankingFetch {
  late RankingQuery _query;

  @override
  Future<Object> build(RankingQuery query) {
    _query = query;
    return runInitial();
  }

  @override
  Future<Object> fetchRanking() => switch (_query.kind) {
    RankingKind.player => PlayerApiService.queryPlayerRanking(
      seasonDate: _query.date,
    ),
    RankingKind.guild => PlayerApiService.queryGuildRanking(
      seasonDate: _query.date,
    ),
    RankingKind.hell => PlayerApiService.queryHellRanking(
      seasonDate: _query.date,
    ),
  };

  @override
  Object? get currentValue => state.value;

  @override
  void applyResult(Object result) {
    if (ref.mounted) state = AsyncData(result);
  }
}

/// 公会成员详情，支持当前赛季与历史日期
@Riverpod(keepAlive: true)
class GuildDetail extends _$GuildDetail with _RankingFetch {
  late GuildDetailQuery _query;

  @override
  Future<Object> build(GuildDetailQuery query) {
    _query = query;
    return runInitial();
  }

  @override
  Future<Object> fetchRanking() => PlayerApiService.queryGuildDetail(
    _query.guildName,
    seasonDate: _query.date,
  );

  @override
  Object? get currentValue => state.value;

  @override
  void applyResult(Object result) {
    if (ref.mounted) state = AsyncData(result);
  }
}
