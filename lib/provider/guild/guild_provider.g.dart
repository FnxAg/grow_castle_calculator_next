// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guild_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 当前用户所在公会的总分（跟随公会详情缓存同步）

@ProviderFor(guildTotalScore)
final guildTotalScoreProvider = GuildTotalScoreProvider._();

/// 当前用户所在公会的总分（跟随公会详情缓存同步）

final class GuildTotalScoreProvider
    extends $FunctionalProvider<int?, int?, int?>
    with $Provider<int?> {
  /// 当前用户所在公会的总分（跟随公会详情缓存同步）
  GuildTotalScoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'guildTotalScoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$guildTotalScoreHash();

  @$internal
  @override
  $ProviderElement<int?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int? create(Ref ref) {
    return guildTotalScore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$guildTotalScoreHash() => r'f82688288c448ec4e1e78446438bed8a95c3c697';
