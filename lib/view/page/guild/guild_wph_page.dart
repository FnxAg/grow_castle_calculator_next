import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/service/api.dart';
import 'package:grow_castle_calculator_next/data/res/store.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_selectors.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/widget/section_header.dart';
import 'package:grow_castle_calculator_next/view/widget/wph_grid.dart';
import 'package:material_ui/material_ui.dart';

/// 公会波速页
class GuildWphPage extends ConsumerStatefulWidget {
  const GuildWphPage({super.key, required this.guildName});

  final String guildName;

  @override
  ConsumerState<GuildWphPage> createState() => _GuildWphPageState();
}

class _GuildWphPageState extends ConsumerState<GuildWphPage> {
  bool _loading = true;
  String? _error;
  List<SeasonWphGroup>? _history;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant GuildWphPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.guildName != widget.guildName) {
      _history = null;
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final store = Stores.appSettingsStore;
    final Object result;
    if (store.thirdPartyApiEnabledNotifier.value) {
      result = await PlayerApiService.queryGuildWphHistory(
        widget.guildName,
        store.apiUrlNotifier.value,
        username: ref.read(currentUsernameProvider),
        guild: ref.read(currentUserGuildProvider),
      );
    } else {
      result = const <SeasonWphGroup>[];
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _loading = false;
      if (result is List<SeasonWphGroup>) {
        _history = result;
      } else if (result is QueryError) {
        _error = switch (result) {
          NameNotFound() || EmptyData() => l10n.emptyData,
          TimeoutError() => l10n.errorQueryTimeout,
          NetworkError(:final message) => message,
        };
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.guildName, overflow: TextOverflow.ellipsis),
            Text(l10n.labelSeasonWPH, style: const TextStyle(fontSize: 12.0)),
          ],
        ),
        bottom: _loading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3.0),
                child: LinearProgressIndicator(minHeight: 3.0),
              )
            : null,
      ),
      body: SafeArea(top: false, child: _buildBody(l10n)),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_loading && _history == null) return const SizedBox.shrink();
    if (_error != null) return _buildError(l10n);
    final history = _history ?? const <SeasonWphGroup>[];
    if (history.isEmpty) {
      return Center(child: Text(l10n.emptyData));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: UIs.padding,
        children: <Widget>[
          for (final group in history) ...[
            SectionHeader(group.season),
            WphGrid(wphs: group.wphs),
          ],
          const SizedBox(height: 8.0),
          Center(
            child: Text(
              l10n.thirdPartyApiDisclaimer,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 32.0),
        ],
      ),
    );
  }

  Widget _buildError(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 36.0, color: scheme.error),
            const SizedBox(height: 12.0),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16.0),
            FilledButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.actionRetry),
            ),
          ],
        ),
      ),
    );
  }
}
