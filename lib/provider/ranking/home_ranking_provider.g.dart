// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_ranking_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(homeRanking)
final homeRankingProvider = HomeRankingProvider._();

final class HomeRankingProvider
    extends
        $FunctionalProvider<
          HomeRankingSummary,
          HomeRankingSummary,
          HomeRankingSummary
        >
    with $Provider<HomeRankingSummary> {
  HomeRankingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeRankingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeRankingHash();

  @$internal
  @override
  $ProviderElement<HomeRankingSummary> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  HomeRankingSummary create(Ref ref) {
    return homeRanking(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeRankingSummary value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeRankingSummary>(value),
    );
  }
}

String _$homeRankingHash() => r'c0049ca9d59a8bbe844d351bad05e845968ffd95';
