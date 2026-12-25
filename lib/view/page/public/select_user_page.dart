import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grow_castle_calculator_next/core/extension/num.dart';
import 'package:grow_castle_calculator_next/l10n/app_localizations.dart';
import 'package:grow_castle_calculator_next/provider/userdata/user_data_provider.dart';
import 'package:grow_castle_calculator_next/view/extension/context_l10n.dart';
import 'package:grow_castle_calculator_next/view/responsive/breakpoints.dart';
import 'package:grow_castle_calculator_next/view/widget/pill_chip/pill_chip.dart';
import 'package:grow_castle_calculator_next/view/widget/unit_summary_sheet.dart';
import 'package:grow_castle_calculator_next/view/widget/username_textfield.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/widget/card/cards.dart';
import 'package:grow_castle_calculator_next/view/widget/notice/top_notice.dart';
import 'package:material_ui/material_ui.dart';

class SelectUserPage extends ConsumerStatefulWidget {
  const SelectUserPage({super.key});

  @override
  ConsumerState<SelectUserPage> createState() => _SelectUserPageState();
}

class _SelectUserPageState extends ConsumerState<SelectUserPage>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(usersProvider);
    final List<String> userList = state.usernames;
    final String currentUsername = state.currentUser.username;
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsUserManagement),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1),
            tooltip: l10n.actionAddUser,
            onPressed: _addUserDialog,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView.builder(
          padding: UIs.padding.copyWith(bottom: 8.0),
          itemCount: userList.length,
          itemBuilder: (ctx, index) {
            final String username = userList[index];
            final user = state.findByUsername(username);
            final String guild = user?.guild ?? '';
            final isDefaultUser = user?.isDefault ?? false;
            return GestureDetector(
              onSecondaryTapUp: (_) => _showUnitSummary(username),
              child: CardTile(
                title: Wrap(
                  spacing: 8.0,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(username),
                    if (guild.isNotEmpty)
                      PillChip(text: guild, leading: Icon(Icons.flag_circle)),
                  ],
                ),
                subtitle: Wrap(
                  spacing: 2,
                  children: [
                    PillChip(
                      text: (user?.wave ?? 1).format(),
                      leading: Icon(Icons.emoji_events),
                    ),
                    PillChip(
                      text: (user?.totalGold ?? 0.0).formatCompact(
                        fractionDigits: 2,
                        english: context.isCompactUnitEnglish,
                        traditional: context.isTraditionalChineseLocale,
                        englishStyle: context.compactEnglishStyle,
                      ),
                      leading: Icon(Icons.monetization_on),
                    ),
                  ],
                ),
                leading: currentUsername == username
                    ? Icon(Icons.check, color: scheme.primary)
                    : const SizedBox(width: 24.0),
                trailing: PopupMenuButton<String>(
                  requestFocus: isDesktopPlatform(),
                  onSelected: (value) {
                    switch (value) {
                      case 'rename':
                        _renameDialog(username);
                        break;
                      case 'delete':
                        showDialog<void>(
                          context: context,
                          builder: (context) =>
                              _DeleteUserDialog(userId: username),
                        );
                        break;
                      case 'summary':
                        _showUnitSummary(username);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    if (!isDefaultUser)
                      PopupMenuItem(
                        value: 'rename',
                        child: Text(l10n.actionRename),
                      ),
                    PopupMenuItem(
                      value: 'summary',
                      child: Text(l10n.tooltipDetails),
                    ),
                    if (!isDefaultUser)
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          l10n.actionDelete,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
                onTap: () {
                  ref.read(usersProvider.notifier).switchToUser(username);
                  Navigator.pop(context);
                },
                onLongPress: () => _showUnitSummary(username),
              ),
            );
          },
        ),
      ),
    );
  }

  /// 打开指定用户的单位汇总
  void _showUnitSummary(String username) {
    final data = ref.read(usersProvider).findByUsername(username);
    if (data == null) {
      showTopNotice(
        context,
        message: AppLocalizations.of(context).errorUserDataNotFound(username),
        noticeType: NoticeType.error,
      );
      return;
    }
    showUnitSummarySheet(context, username: username, data: data);
  }

  void _addUserDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => const _AddUserDialog(),
    );
  }

  void _renameDialog(String username) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _EditUserDialog(username: username),
    );
  }
}

/// 删除用户确认对话框，3 秒倒计时后允许删除
class _DeleteUserDialog extends ConsumerStatefulWidget {
  const _DeleteUserDialog({required this.userId});

  final String userId;

  @override
  ConsumerState<_DeleteUserDialog> createState() => _DeleteUserDialogState();
}

class _DeleteUserDialogState extends ConsumerState<_DeleteUserDialog> {
  static const int _countdownSeconds = 3;
  Timer? _timer;
  int _remaining = _countdownSeconds;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _remaining--;
        if (_remaining <= 0) {
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool ready = _remaining <= 0;
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.dialogDeleteUser),
      content: Text(l10n.dialogDeleteUserConfirm(widget.userId)),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(l10n.actionCancel),
        ),
        // 倒计时中
        TextButton(
          onPressed: ready
              ? () {
                  ref.read(usersProvider.notifier).deleteUser(widget.userId);
                  Navigator.of(context).pop();
                }
              : null,
          child: Text(
            ready ? l10n.actionDelete : '$_remaining s',
            style: const TextStyle(color: Colors.red),
          ),
        ),
      ],
    );
  }
}

class _AddUserDialog extends ConsumerStatefulWidget {
  const _AddUserDialog();

  @override
  ConsumerState<_AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends ConsumerState<_AddUserDialog> {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _guildController = TextEditingController();

  @override
  void dispose() {
    _userController.dispose();
    _guildController.dispose();
    super.dispose();
  }

  void _submit() {
    final username = _userController.text.trim();
    if (username.isNotEmpty) {
      try {
        ref.read(usersProvider.notifier).createUser(username, guild: _guildController.text.trim());
        ref.read(usersProvider.notifier).switchToUser(username);
      } catch (e) {
        showTopNotice(
          context,
          message: e.toString(),
          noticeType: NoticeType.error,
        );
      }
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool isSubmitEnabled = _userController.text.trim().isNotEmpty;
    return AlertDialog(
      title: Text(l10n.actionAddUser),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NameTextField(
            controller: _userController,
            labelText: l10n.labelUsername,
            onChanged: (value) {
              setState(() {});
            },
            autofocus: true,
            requiredMark: true,
          ),
          const SizedBox(height: 8.0),
          NameTextField(
            controller: _guildController,
            labelText: l10n.tabGuild,
            autofocus: false,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          onPressed: isSubmitEnabled ? _submit : null,
          child: Text(l10n.actionAdd),
        ),
      ],
    );
  }
}

class _EditUserDialog extends ConsumerStatefulWidget {
  const _EditUserDialog({required this.username});

  final String username;

  @override
  ConsumerState<_EditUserDialog> createState() => _EditUserDialogState();
}

class _EditUserDialogState extends ConsumerState<_EditUserDialog> {
  late final TextEditingController _userController;
  late final TextEditingController _guildController;

  @override
  void initState() {
    super.initState();
    _userController = TextEditingController(text: widget.username);
    _guildController = TextEditingController(
      text:
          ref.read(usersProvider).findByUsername(widget.username)?.guild ?? '',
    );
  }

  @override
  void dispose() {
    _userController.dispose();
    _guildController.dispose();
    super.dispose();
  }

  void _submit() {
    final String newUsername = _userController.text.trim();
    final String newGuild = _guildController.text.trim();
    final String oldGuild =
        ref.read(usersProvider).findByUsername(widget.username)?.guild ?? '';
    final bool renamed =
        newUsername.isNotEmpty && newUsername != widget.username;
    try {
      if (renamed) {
        ref.read(usersProvider.notifier).renameUser(widget.username, newUsername);
      }
      if (newGuild != oldGuild) {
        ref.read(usersProvider.notifier).setUserGuild(
          renamed ? newUsername : widget.username,
          newGuild,
        );
      }
    } catch (e) {
      showTopNotice(
        context,
        message: e.toString(),
        noticeType: NoticeType.error,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool isSubmitEnabled =
        _userController.text.trim().isNotEmpty &&
        (_userController.text.trim() != widget.username ||
            _guildController.text.trim() !=
                ref.read(usersProvider).findByUsername(widget.username)?.guild);
    return AlertDialog(
      title: Text(l10n.dialogEditUser),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NameTextField(
            controller: _userController,
            labelText: l10n.labelUsername,
            onChanged: (value) {
              setState(() {});
            },
            autofocus: true,
            requiredMark: true,
          ),
          const SizedBox(height: 8.0),
          NameTextField(
            controller: _guildController,
            labelText: l10n.tabGuild,
            onChanged: (value) {
              setState(() {});
            },
            autofocus: false,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          onPressed: isSubmitEnabled ? _submit : null,
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}
