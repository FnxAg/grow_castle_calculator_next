import 'package:grow_castle_calculator_next/core/format/compact_number.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// 界面语言。[system] 表示跟随设备语言（由 MaterialApp 自己解析）
///
/// 枚举名会按 [name] 持久化，改动名字等于让老用户的设置失效。
enum AppLanguage {
  system,
  zhHans,
  zhHant,
  en;

  /// 与 MaterialApp.locale 对应：system 返回 null，交给系统解析。
  /// 繁体必须带 Hant 脚本，不能写成 `Locale('zhHant')`
  Locale? get locale => switch (this) {
    system => null,
    zhHans => const Locale('zh'),
    zhHant => Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    en => const Locale('en'),
  };
}

class AppSettingsStore {
  static const String _boxName = 'app_meta';
  static const String _themeModeKey = 'themeMode';
  static const String _languageKey = 'language';
  static const String _compactUnitEnglishKey = 'compactUnitEnglish';
  static const String _compactEnglishStyleKey = 'compactEnglishStyle';
  static const String _apiUrlKey = 'apiUrl';
  static const String _thirdPartyApiEnabledKey = 'thirdPartyApiEnabled';
  static const String _autoLastOnlineEnabledKey = 'autoLastOnlineEnabled';
  static const String _lastOnlineConcurrencyKey = 'lastOnlineConcurrency';
  static const String _gameTrackEnabledKey = 'gameTrackEnabled';
  static const String _gameTrackIntervalMinutesKey = 'gameTrackIntervalMinutes';
  static const String _sidebarExpandedKey = 'sidebarExpanded';
  static const String _guildMemberCardsKey = 'guildMemberCards';

  static const String defaultApiUrl = 'https://fnxag.eu.org/gcapi';

  static const int defaultLastOnlineConcurrency = 3;
  static const int defaultGameTrackIntervalMinutes = 720;

  final Box _box;
  final ValueNotifier<ThemeMode> themeModeNotifier;
  final ValueNotifier<AppLanguage> languageNotifier;

  /// 中文界面下数字缩写是否使用英文单位（K/M/B），默认中文（万/亿）
  final ValueNotifier<bool> compactUnitEnglishNotifier;

  /// 英文缩写单位的显示风格，默认标准
  final ValueNotifier<CompactEnglishStyle> compactEnglishStyleNotifier;
  final ValueNotifier<String> apiUrlNotifier;
  final ValueNotifier<bool> thirdPartyApiEnabledNotifier;
  final ValueNotifier<bool> autoLastOnlineEnabledNotifier;
  final ValueNotifier<int> lastOnlineConcurrencyNotifier;
  final ValueNotifier<bool> gameTrackEnabledNotifier;
  final ValueNotifier<int> gameTrackIntervalMinutesNotifier;
  final ValueNotifier<bool> sidebarExpandedNotifier;
  final ValueNotifier<bool> guildMemberCardsNotifier;

  AppSettingsStore()
    : _box = Hive.box(_boxName),
      themeModeNotifier = ValueNotifier<ThemeMode>(
        _readThemeMode(Hive.box(_boxName)),
      ),
      languageNotifier = ValueNotifier<AppLanguage>(
        _readLanguage(Hive.box(_boxName)),
      ),
      compactUnitEnglishNotifier = ValueNotifier<bool>(
        _readCompactUnitEnglish(Hive.box(_boxName)),
      ),
      compactEnglishStyleNotifier = ValueNotifier<CompactEnglishStyle>(
        _readCompactEnglishStyle(Hive.box(_boxName)),
      ),
      apiUrlNotifier = ValueNotifier<String>(_readApiUrl(Hive.box(_boxName))),
      thirdPartyApiEnabledNotifier = ValueNotifier<bool>(
        _readThirdPartyApiEnabled(Hive.box(_boxName)),
      ),
      autoLastOnlineEnabledNotifier = ValueNotifier<bool>(
        _readAutoLastOnlineEnabled(Hive.box(_boxName)),
      ),
      lastOnlineConcurrencyNotifier = ValueNotifier<int>(
        _readLastOnlineConcurrency(Hive.box(_boxName)),
      ),
      gameTrackEnabledNotifier = ValueNotifier<bool>(
        _readGameTrackEnabled(Hive.box(_boxName)),
      ),
      gameTrackIntervalMinutesNotifier = ValueNotifier<int>(
        _readGameTrackIntervalMinutes(Hive.box(_boxName)),
      ),
      sidebarExpandedNotifier = ValueNotifier<bool>(
        _readSidebarExpanded(Hive.box(_boxName)),
      ),
      guildMemberCardsNotifier = ValueNotifier<bool>(
        _readGuildMemberCards(Hive.box(_boxName)),
      );

  static ThemeMode _readThemeMode(Box box) {
    final raw = box.get(_themeModeKey);
    for (final mode in ThemeMode.values) {
      if (mode.name == raw) {
        return mode;
      }
    }
    return ThemeMode.system;
  }

  static AppLanguage _readLanguage(Box box) {
    final raw = box.get(_languageKey);
    for (final language in AppLanguage.values) {
      if (language.name == raw) {
        return language;
      }
    }
    return AppLanguage.system;
  }

  void setLanguage(AppLanguage language) {
    if (languageNotifier.value == language) {
      return;
    }
    languageNotifier.value = language;
    _box.put(_languageKey, language.name);
  }

  static bool _readCompactUnitEnglish(Box box) {
    final raw = box.get(_compactUnitEnglishKey);
    return raw is bool ? raw : false;
  }

  void setCompactUnitEnglish(bool english) {
    if (compactUnitEnglishNotifier.value == english) {
      return;
    }
    compactUnitEnglishNotifier.value = english;
    _box.put(_compactUnitEnglishKey, english);
  }

  static CompactEnglishStyle _readCompactEnglishStyle(Box box) {
    final raw = box.get(_compactEnglishStyleKey);
    for (final style in CompactEnglishStyle.values) {
      if (style.name == raw) return style;
    }
    return CompactEnglishStyle.standard;
  }

  void setCompactEnglishStyle(CompactEnglishStyle style) {
    if (compactEnglishStyleNotifier.value == style) {
      return;
    }
    compactEnglishStyleNotifier.value = style;
    _box.put(_compactEnglishStyleKey, style.name);
  }

  /// 重新从 box 读取全部设置并刷新各 notifier（数据恢复/导入后调用；
  /// ValueNotifier 等值不触发通知，安全）
  void reload() {
    themeModeNotifier.value = _readThemeMode(_box);
    languageNotifier.value = _readLanguage(_box);
    compactUnitEnglishNotifier.value = _readCompactUnitEnglish(_box);
    compactEnglishStyleNotifier.value = _readCompactEnglishStyle(_box);
    apiUrlNotifier.value = _readApiUrl(_box);
    thirdPartyApiEnabledNotifier.value = _readThirdPartyApiEnabled(_box);
    autoLastOnlineEnabledNotifier.value = _readAutoLastOnlineEnabled(_box);
    lastOnlineConcurrencyNotifier.value = _readLastOnlineConcurrency(_box);
    gameTrackEnabledNotifier.value = _readGameTrackEnabled(_box);
    gameTrackIntervalMinutesNotifier.value = _readGameTrackIntervalMinutes(
      _box,
    );
    sidebarExpandedNotifier.value = _readSidebarExpanded(_box);
    guildMemberCardsNotifier.value = _readGuildMemberCards(_box);
  }

  void setThemeMode(ThemeMode mode) {
    if (themeModeNotifier.value == mode) {
      return;
    }
    themeModeNotifier.value = mode;
    _box.put(_themeModeKey, mode.name);
  }

  static String _readApiUrl(Box box) {
    final raw = box.get(_apiUrlKey);
    if (raw is String && raw.trim().isNotEmpty) {
      return raw;
    }
    return defaultApiUrl;
  }

  static bool _readThirdPartyApiEnabled(Box box) {
    final raw = box.get(_thirdPartyApiEnabledKey);
    return raw is bool ? raw : true;
  }

  void setThirdPartyApiEnabled(bool enabled) {
    if (thirdPartyApiEnabledNotifier.value == enabled) {
      return;
    }
    thirdPartyApiEnabledNotifier.value = enabled;
    _box.put(_thirdPartyApiEnabledKey, enabled);
  }

  void setApiUrl(String url) {
    final value = url.trim().isEmpty ? defaultApiUrl : url.trim();
    if (apiUrlNotifier.value == value) {
      return;
    }
    apiUrlNotifier.value = value;
    _box.put(_apiUrlKey, value);
  }

  static bool _readAutoLastOnlineEnabled(Box box) {
    final raw = box.get(_autoLastOnlineEnabledKey);
    return raw is bool ? raw : true;
  }

  void setAutoLastOnlineEnabled(bool enabled) {
    if (autoLastOnlineEnabledNotifier.value == enabled) {
      return;
    }
    autoLastOnlineEnabledNotifier.value = enabled;
    _box.put(_autoLastOnlineEnabledKey, enabled);
  }

  /// 读取"查询并发数"；未设置过或非法值时回退默认值
  static int _readLastOnlineConcurrency(Box box) {
    final raw = box.get(_lastOnlineConcurrencyKey);
    if (raw is int && raw >= 1) {
      return raw.clamp(1, 10);
    }
    return defaultLastOnlineConcurrency;
  }

  void setLastOnlineConcurrency(int concurrency) {
    final value = concurrency.clamp(1, 10);
    if (lastOnlineConcurrencyNotifier.value == value) {
      return;
    }
    lastOnlineConcurrencyNotifier.value = value;
    _box.put(_lastOnlineConcurrencyKey, value);
  }

  static bool _readGameTrackEnabled(Box box) {
    final raw = box.get(_gameTrackEnabledKey);
    return raw is bool ? raw : false;
  }

  void setGameTrackEnabled(bool enabled) {
    if (gameTrackEnabledNotifier.value == enabled) return;
    gameTrackEnabledNotifier.value = enabled;
    _box.put(_gameTrackEnabledKey, enabled);
  }

  static int _readGameTrackIntervalMinutes(Box box) {
    final raw = box.get(_gameTrackIntervalMinutesKey);
    if (raw is int && raw >= 1) return raw.clamp(1, 43200);
    return defaultGameTrackIntervalMinutes;
  }

  void setGameTrackIntervalMinutes(int minutes) {
    final value = minutes.clamp(1, 43200);
    if (gameTrackIntervalMinutesNotifier.value == value) return;
    gameTrackIntervalMinutesNotifier.value = value;
    _box.put(_gameTrackIntervalMinutesKey, value);
  }

  static bool _readSidebarExpanded(Box box) {
    final raw = box.get(_sidebarExpandedKey);
    return raw is bool ? raw : true;
  }

  void setSidebarExpanded(bool expanded) {
    if (sidebarExpandedNotifier.value == expanded) return;
    sidebarExpandedNotifier.value = expanded;
    _box.put(_sidebarExpandedKey, expanded);
  }

  static bool _readGuildMemberCards(Box box) {
    final raw = box.get(_guildMemberCardsKey);
    return raw is bool ? raw : true;
  }

  void setGuildMemberCards(bool cards) {
    if (guildMemberCardsNotifier.value == cards) return;
    guildMemberCardsNotifier.value = cards;
    _box.put(_guildMemberCardsKey, cards);
  }
}
