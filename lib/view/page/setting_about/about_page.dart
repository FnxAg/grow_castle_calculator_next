import 'package:grow_castle_calculator_next/icon/icons.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/utils/divider.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/responsive/breakpoints.dart';
import 'package:material_ui/material_ui.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/notice/top_notice.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  PackageInfo? _packageInfo;

  @override
  void initState() {
    super.initState();
    _getPackageInfo();
  }

  void _getPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _packageInfo = info);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsAbout)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: UIs.padding,
          children: [
            _buildHeader(context),
            CardTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.aboutAdaptedVersion),
              subtitle: const Text('v1.51.12'),
            ),
            // CardTile(
            //   leading: const Icon(Icons.menu_book_outlined),
            //   title: Text(l10n.aboutGuide),
            //   subtitle: const Text('https://ariyara.cc/posts/gcc-next-guide/'),
            //   trailing: const Icon(Icons.open_in_new),
            //   onTap: () =>
            //       _launchUrl('https://ariyara.cc/posts/gcc-next-guide/'),
            // ),
            CardTile(
              leading: const Icon(Icons.api),
              title: Text(l10n.aboutThirdPartyApiInfo),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(l10n.settingsThirdPartyApi),
                  content: Text(l10n.dialogThirdPartyApiBody),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.actionGotIt),
                    ),
                  ],
                ),
              ),
            ),
            CardTile(
              leading: const Icon(Icons.code),
              title: Text(l10n.aboutGithubRepo),
              subtitle: const Text('FnxAg/grow_castle_calculator_next'),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => _launchUrl(
                'https://github.com/FnxAg/grow_castle_calculator_next',
              ),
            ),
            CardTile(
              leading: const Icon(Icons.code),
              title: Text(l10n.aboutOriginalGithubRepo),
              subtitle: const Text('FnxAg/GrowCastleCalculator'),
              trailing: const Icon(Icons.open_in_new),
              onTap: () =>
                  _launchUrl('https://github.com/FnxAg/GrowCastleCalculator'),
            ),
            CardTile(
              leading: const Icon(Icons.link),
              title: Text(l10n.aboutQqGroup),
              subtitle: const Text('913331981'),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => _launchUrl('https://qm.qq.com/q/FMLqiMRbai'),
            ),
            CardTile(
              leading: const Icon(Icons.discord),
              title: Text('Discord'),
              subtitle: const Text('https://discord.gg/QDTbxeHQGX'),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => _launchUrl('https://discord.gg/QDTbxeHQGX'),
            ),
            CardTile(
              leading: const Icon(Icons.email),
              title: Text(l10n.aboutDeveloperEmail),
              subtitle: const Text('fnxag@qq.com'),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => _launchUrl('mailto:fnxag@qq.com'),
            ),
            CardTile(
              leading: const Icon(Icons.flag_circle),
              title: Text(l10n.aboutOurGuild),
              subtitle: const Text('POC / POC 2'),
            ),
            CardTile(
              leading: const Icon(Icons.verified_outlined),
              title: Text('LICENSE'),
              subtitle: Text(l10n.aboutLicenseNotice),
            ),
            CardTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(l10n.aboutOpenSourceLicenses),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showLicensePage(
                context: context,
                useRootNavigator: true,
                applicationName: _packageInfo?.appName ?? 'GCC Next',
                applicationIcon: AppIcons.icon(size: 72.0),
              ),
            ),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final info = _packageInfo;
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 16),
      child: Column(
        children: [
          GestureDetector(
            onLongPress: () => showTopNotice(context, message: l10n.fromDev),
            child: AppIcons.icon(size: 88.0),
          ),
          Text(
            info?.appName ?? 'GCC Next',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          if (info != null) ...[
            const SizedBox(height: 4),
            Text(
              'v${info.version}${!isDesktopPlatform() ? ' (${info.buildNumber})' : ''}',
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context).aboutTagline,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _launchUrl('https://github.com/FnxAg'),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'GCC Next developed by '),
                  TextSpan(
                    text: 'FnxAg',
                    style: TextStyle(color: scheme.primary),
                  ),
                ],
              ),
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      showTopNotice(
        context,
        message: AppLocalizations.of(context).snackCannotOpenLink(url),
        noticeType: NoticeType.error,
      );
    }
  }
}
