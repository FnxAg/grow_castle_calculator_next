import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:grow_castle_calculator_next/icon/crystal.dart';
import 'package:grow_castle_calculator_next/utils/ui.dart';
import 'package:grow_castle_calculator_next/view/widget/animated_widget/animated_text_switcher.dart';
import 'package:grow_castle_calculator_next/view/widget/pill_chip/pill_chip.dart';
import 'package:material_ui/material_ui.dart';

/// 成员卡片/列表切换所需的展示数据
class GuildMemberMorphItem {
  const GuildMemberMorphItem({
    required this.rankText,
    required this.name,
    required this.isSelf,
    required this.lastOnline,
    required this.reward,
    required this.seasonRank,
    required this.hellRank,
    required this.waveText,
    required this.seasonScoreText,
    required this.scoreText,
    required this.onTap,
  });

  final String rankText;
  final String name;
  final bool isSelf;
  final String lastOnline;
  final int reward;
  final int? seasonRank;
  final int? hellRank;
  final String waveText;
  final String seasonScoreText;
  final String scoreText;
  final VoidCallback onTap;
}

/// 成员区：卡片网格与列表间逐元素形变
class GuildMemberMorphView extends StatefulWidget {
  const GuildMemberMorphView({
    super.key,
    required this.cards,
    required this.items,
  });

  /// true 为卡片网格，false 为列表
  final bool cards;
  final List<GuildMemberMorphItem> items;

  @override
  State<GuildMemberMorphView> createState() => _GuildMemberMorphViewState();
}

class _GuildMemberMorphViewState extends State<GuildMemberMorphView>
    with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: 280);
  static const Curve _curve = Curves.easeOutCubic;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
    value: widget.cards ? 0.0 : 1.0,
  );
  bool _disableAnimations = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(covariant GuildMemberMorphView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cards == widget.cards) return;
    final target = widget.cards ? 0.0 : 1.0;
    if (_disableAnimations) {
      _controller.value = target;
    } else {
      _controller.animateTo(target, duration: _duration, curve: _curve);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final cardColor =
        ListTileTheme.of(context).tileColor ?? scheme.surfaceContainerLow;
    final titleGap = 16.0 + Theme.of(context).visualDensity.horizontal * 2.0;
    final metricStyle = (textTheme.bodyMedium ?? const TextStyle())
        .copyWith(fontSize: 14.0, fontWeight: FontWeight.bold);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Material(
          type: MaterialType.transparency,
          child: _MorphLayout(
            progress: t,
            spacing: UIs.cardFieldPadding.vertical,
            minCardWidth: 180.0,
            children: [
              for (final item in widget.items)
                _MorphMember(
                  progress: t,
                  cardColor: cardColor,
                  titleGap: titleGap,
                  hasReward: item.reward != 0,
                  hasSeasonRank: item.seasonRank != null,
                  hasHellRank: item.hellRank != null,
                  children: _buildSlots(
                    scheme,
                    metricStyle,
                    item,
                    t,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildSlots(
    ColorScheme scheme,
    TextStyle metricStyle,
    GuildMemberMorphItem item,
    double t,
  ) {
    final nameStyle = TextStyle(
      fontSize: 14.0,
      fontWeight: item.isSelf ? FontWeight.bold : null,
      color: item.isSelf ? scheme.primary : scheme.onSurface,
    );
    final gridOpacity = (1.0 - t).clamp(0.0, 1.0);
    final tileOpacity = t.clamp(0.0, 1.0);
    return [
      CircleAvatar(
        radius: 12.0,
        backgroundColor: item.isSelf
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest,
        child: Text(
          item.rankText,
          style: TextStyle(
            fontSize: 11.0,
            fontWeight: FontWeight.bold,
            color: item.isSelf ? scheme.onPrimaryContainer : scheme.onSurface,
          ),
        ),
      ),
      Text(
        item.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: nameStyle,
      ),
      PillChip(
        text: item.lastOnline,
        leading: const Icon(Icons.access_time),
      ),
      if (item.reward != 0)
        PillChip(
          text: '${item.reward}',
          leading: CrystalIcon(size: 12.0, color: scheme.primary),
        )
      else
        const SizedBox.shrink(),
      Opacity(
        opacity: item.seasonRank == null ? gridOpacity : 1.0,
        child: _rankChip(item.seasonRank, Icons.eco, scheme),
      ),
      Opacity(
        opacity: item.hellRank == null ? gridOpacity : 1.0,
        child: _rankChip(item.hellRank, Icons.all_inclusive, scheme),
      ),
      Opacity(
        opacity: gridOpacity,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events_rounded, size: 14.0, color: scheme.primary),
            const SizedBox(width: 4.0),
            AnimatedTextSwitcher(
              alignment: Alignment.centerLeft,
              child: Text(
                item.waveText,
                key: ValueKey(item.waveText),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: metricStyle,
              ),
            ),
          ],
        ),
      ),
      Opacity(
        opacity: gridOpacity,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.eco, size: 14.0, color: scheme.primary),
            const SizedBox(width: 4.0),
            AnimatedTextSwitcher(
              alignment: Alignment.centerLeft,
              child: Text(
                item.seasonScoreText,
                key: ValueKey(item.seasonScoreText),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: metricStyle,
              ),
            ),
          ],
        ),
      ),
      Opacity(
        opacity: tileOpacity,
        child: AnimatedTextSwitcher(
          alignment: Alignment.centerRight,
          child: Text(
            item.scoreText,
            key: ValueKey(item.scoreText),
            maxLines: 1,
            textAlign: TextAlign.right,
            style: metricStyle,
          ),
        ),
      ),
      Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(UIs.cardRadiusValue),
          child: const SizedBox.expand(),
        ),
      ),
    ];
  }

  Widget _rankChip(int? rank, IconData icon, ColorScheme scheme) {
    final hasRank = rank != null;
    return PillChip(
      text: hasRank ? '#$rank' : '—',
      leading: Icon(
        icon,
        color: hasRank ? scheme.primary : scheme.onSurfaceVariant,
      ),
      backgroundColor: hasRank ? null : scheme.surfaceContainerHighest,
      textStyle: hasRank ? null : TextStyle(color: scheme.onSurfaceVariant),
    );
  }
}

const int _avatarSlot = 0;
const int _nameSlot = 1;
const int _lastOnlineSlot = 2;
const int _rewardSlot = 3;
const int _seasonRankSlot = 4;
const int _hellRankSlot = 5;
const int _waveSlot = 6;
const int _seasonScoreSlot = 7;
const int _scoreSlot = 8;
const int _inkSlot = 9;
const int _slotCount = 10;

enum _MorphPass { measure, morph }

class _MorphLayout extends MultiChildRenderObjectWidget {
  const _MorphLayout({
    required this.progress,
    required this.spacing,
    required this.minCardWidth,
    required super.children,
  });

  final double progress;
  final double spacing;
  final double minCardWidth;

  @override
  _RenderMorphLayout createRenderObject(BuildContext context) {
    return _RenderMorphLayout(
      progress: progress,
      spacing: spacing,
      minCardWidth: minCardWidth,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderMorphLayout renderObject,
  ) {
    renderObject
      ..setProgress(progress)
      ..setSpacing(spacing)
      ..setMinCardWidth(minCardWidth);
  }
}

class _MorphParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderMorphLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _MorphParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _MorphParentData> {
  _RenderMorphLayout({
    required this.progress,
    required this.spacing,
    required this.minCardWidth,
  });

  double progress;
  double spacing;
  double minCardWidth;

  void setProgress(double value) {
    if (value == progress) return;
    progress = value;
    markNeedsLayout();
  }

  void setSpacing(double value) {
    if (value == spacing) return;
    spacing = value;
    markNeedsLayout();
  }

  void setMinCardWidth(double value) {
    if (value == minCardWidth) return;
    minCardWidth = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _MorphParentData) {
      child.parentData = _MorphParentData();
    }
  }

  @override
  void performLayout() {
    final double width = constraints.maxWidth;
    final double available = math.max(0.0, width - spacing * 2.0);
    final int columns = (available / minCardWidth).floor().clamp(1, 6).toInt();
    final double cardWidth = (available - spacing * (columns - 1)) / columns;
    final double tileWidth = math.max(0.0, width - 8.0);
    final List<RenderBox> children = getChildrenAsList();
    final int count = children.length;
    final List<double> gridHeights = List<double>.filled(count, 0.0);
    final List<double> tileHeights = List<double>.filled(count, 0.0);
    for (var i = 0; i < count; i++) {
      final child = children[i] as _RenderMorphMember;
      child.gridWidth = cardWidth;
      child.tileWidth = tileWidth;
      child.layoutPass = _MorphPass.measure;
      child.layout(const BoxConstraints(), parentUsesSize: true);
      gridHeights[i] = child.gridHeight;
      tileHeights[i] = child.tileHeight;
    }

    final List<double> gridTops = List<double>.filled(count, 0.0);
    final int rows = count == 0 ? 0 : (count / columns).ceil();
    double rowY = spacing;
    for (var row = 0; row < rows; row++) {
      double rowHeight = 0.0;
      for (var col = 0; col < columns; col++) {
        final index = row * columns + col;
        if (index >= count) break;
        rowHeight = math.max(rowHeight, gridHeights[index]);
      }
      for (var col = 0; col < columns; col++) {
        final index = row * columns + col;
        if (index >= count) break;
        gridTops[index] = rowY;
      }
      rowY += rowHeight + spacing;
    }
    final double gridTotal = rows == 0 ? 0.0 : rowY;

    final List<double> tileTops = List<double>.filled(count, 0.0);
    double tileTotal = 0.0;
    for (var i = 0; i < count; i++) {
      tileTops[i] = tileTotal;
      tileTotal += tileHeights[i] + 4.0;
    }

    final double t = progress.clamp(0.0, 1.0);
    final double totalHeight = gridTotal + (tileTotal - gridTotal) * t;
    size = constraints.constrain(Size(width, totalHeight));

    for (var i = 0; i < count; i++) {
      final gridRect = Rect.fromLTWH(
        spacing + (i % columns) * (cardWidth + spacing),
        gridTops[i],
        cardWidth,
        gridHeights[i],
      );
      final tileRect = Rect.fromLTWH(
        4.0,
        tileTops[i] + 2.0,
        tileWidth,
        tileHeights[i],
      );
      final rect = Rect.fromLTRB(
        gridRect.left + (tileRect.left - gridRect.left) * t,
        gridRect.top + (tileRect.top - gridRect.top) * t,
        gridRect.right + (tileRect.right - gridRect.right) * t,
        gridRect.bottom + (tileRect.bottom - gridRect.bottom) * t,
      );
      final child = children[i] as _RenderMorphMember;
      child.layoutPass = _MorphPass.morph;
      // 非紧约束：子节点内部尺寸变化（如在线时间文本更新）需冒泡回本层重排
      child.layout(
        BoxConstraints(maxWidth: rect.width, maxHeight: rect.height),
        parentUsesSize: true,
      );
      final parentData = child.parentData! as _MorphParentData;
      parentData.offset = rect.topLeft;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}

class _MorphMember extends MultiChildRenderObjectWidget {
  const _MorphMember({
    required this.progress,
    required this.cardColor,
    required this.titleGap,
    required this.hasReward,
    required this.hasSeasonRank,
    required this.hasHellRank,
    required super.children,
  });

  final double progress;
  final Color cardColor;
  final double titleGap;
  final bool hasReward;
  final bool hasSeasonRank;
  final bool hasHellRank;

  @override
  _RenderMorphMember createRenderObject(BuildContext context) {
    return _RenderMorphMember(
      progress: progress,
      cardColor: cardColor,
      titleGap: titleGap,
      hasReward: hasReward,
      hasSeasonRank: hasSeasonRank,
      hasHellRank: hasHellRank,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderMorphMember renderObject,
  ) {
    renderObject
      ..setProgress(progress)
      ..setCardColor(cardColor)
      ..setTitleGap(titleGap)
      ..setHasReward(hasReward)
      ..setHasSeasonRank(hasSeasonRank)
      ..setHasHellRank(hasHellRank);
  }
}

class _RenderMorphMember extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _MorphParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _MorphParentData> {
  _RenderMorphMember({
    required this.progress,
    required this.cardColor,
    required this.titleGap,
    required this.hasReward,
    required this.hasSeasonRank,
    required this.hasHellRank,
  });

  double progress;
  Color cardColor;
  double titleGap;
  bool hasReward;
  bool hasSeasonRank;
  bool hasHellRank;
  _MorphPass layoutPass = _MorphPass.morph;
  double gridWidth = 0.0;
  double tileWidth = 0.0;
  double gridHeight = 0.0;
  double tileHeight = 0.0;

  final List<Rect> _gridRects = List<Rect>.filled(_slotCount, Rect.zero);
  final List<Rect> _tileRects = List<Rect>.filled(_slotCount, Rect.zero);

  void setProgress(double value) {
    if (value == progress) return;
    progress = value;
    markNeedsLayout();
  }

  void setCardColor(Color value) {
    if (value == cardColor) return;
    cardColor = value;
    markNeedsPaint();
  }

  void setTitleGap(double value) {
    if (value == titleGap) return;
    titleGap = value;
    markNeedsLayout();
  }

  void setHasReward(bool value) {
    if (value == hasReward) return;
    hasReward = value;
    markNeedsLayout();
  }

  void setHasSeasonRank(bool value) {
    if (value == hasSeasonRank) return;
    hasSeasonRank = value;
    markNeedsLayout();
  }

  void setHasHellRank(bool value) {
    if (value == hasHellRank) return;
    hasHellRank = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _MorphParentData) {
      child.parentData = _MorphParentData();
    }
  }

  /// 端点布局：按指定宽度量出该模式下各元素位置
  void _layoutEndpoint({required bool grid, required double width}) {
    final List<RenderBox> children = getChildrenAsList();
    final List<Size> sizes = List<Size>.filled(_slotCount, Size.zero);
    for (var i = 0; i < _inkSlot; i++) {
      final RenderBox child = children[i];
      child.layout(const BoxConstraints(), parentUsesSize: true);
      sizes[i] = child.size;
    }

    final Size avatar = sizes[_avatarSlot];
    final Size name = sizes[_nameSlot];
    final Size lastOnline = sizes[_lastOnlineSlot];
    final Size reward = sizes[_rewardSlot];
    final Size seasonRank = sizes[_seasonRankSlot];
    final Size hellRank = sizes[_hellRankSlot];
    final Size wave = sizes[_waveSlot];
    final Size seasonScore = sizes[_seasonScoreSlot];
    final Size score = sizes[_scoreSlot];

    if (grid) {
      // 卡片布局
      _gridRects.fillRange(0, _slotCount, Rect.zero);
      const double padH = 12.0;
      const double padV = 10.0;
      final double headerHeight = math.max(
        avatar.height,
        math.max(lastOnline.height, name.height),
      );
      _gridRects[_avatarSlot] = Rect.fromLTWH(
        padH,
        padV + (headerHeight - avatar.height) / 2.0,
        avatar.width,
        avatar.height,
      );
      _gridRects[_lastOnlineSlot] = Rect.fromLTWH(
        width - padH - lastOnline.width,
        padV + (headerHeight - lastOnline.height) / 2.0,
        lastOnline.width,
        lastOnline.height,
      );
      final double nameX = padH + avatar.width + 8.0;
      final double nameWidth = math.max(
        0.0,
        width - padH - lastOnline.width - nameX,
      );
      _gridRects[_nameSlot] = Rect.fromLTWH(
        nameX,
        padV + (headerHeight - name.height) / 2.0,
        nameWidth,
        name.height,
      );
      double y = padV + headerHeight + 8.0;
      _gridRects[_waveSlot] = Rect.fromLTWH(padH, y, wave.width, wave.height);
      y += wave.height + 6.0;
      _gridRects[_seasonScoreSlot] = Rect.fromLTWH(
        padH,
        y,
        seasonScore.width,
        seasonScore.height,
      );
      y += seasonScore.height + 6.0;
      final double chipsHeight = math.max(
        seasonRank.height,
        math.max(hellRank.height, hasReward ? reward.height : 0.0),
      );
      _gridRects[_seasonRankSlot] = Rect.fromLTWH(
        padH,
        y + (chipsHeight - seasonRank.height) / 2.0,
        seasonRank.width,
        seasonRank.height,
      );
      _gridRects[_hellRankSlot] = Rect.fromLTWH(
        padH + seasonRank.width + 4.0,
        y + (chipsHeight - hellRank.height) / 2.0,
        hellRank.width,
        hellRank.height,
      );
      if (hasReward) {
        _gridRects[_rewardSlot] = Rect.fromLTWH(
          width - padH - reward.width,
          y + (chipsHeight - reward.height) / 2.0,
          reward.width,
          reward.height,
        );
      }
      y += chipsHeight;
      gridHeight = y + padV;
      return;
    }

    // 列表布局：对齐 ListTile 的 M3 默认值
    _tileRects.fillRange(0, _slotCount, Rect.zero);
    const double padStart = 16.0;
    const double padEnd = 24.0;
    const double minLeadingWidth = 24.0;
    const double minTileHeight = 44.0;
    const double minVerticalPadding = 8.0;
    final double contentWidth = math.max(0.0, width - padStart - padEnd);
    final double titleStart = math.max(minLeadingWidth, avatar.width) + titleGap;
    final double trailingWidth = lastOnline.width + 4.0 + score.width;
    final double trailingHeight = math.max(lastOnline.height, score.height);
    final double adjustedTrailing = math.max(trailingWidth + titleGap, 32.0);
    final double titleMaxWidth = math.max(
      0.0,
      contentWidth - titleStart - adjustedTrailing,
    );
    final double titleX = padStart + titleStart;
    final double trailingX = padStart + contentWidth - trailingWidth;

    final List<(int, Size)> wrapItems = <(int, Size)>[
      (_nameSlot, Size(math.min(name.width, titleMaxWidth), name.height)),
      if (hasReward) (_rewardSlot, reward),
      if (hasSeasonRank) (_seasonRankSlot, seasonRank),
      if (hasHellRank) (_hellRankSlot, hellRank),
    ];
    final List<List<(int, Size)>> lines = [];
    for (final item in wrapItems) {
      if (lines.isEmpty) {
        lines.add([item]);
        continue;
      }
      final line = lines.last;
      double lineWidth = 2.0 * (line.length - 1);
      for (final entry in line) {
        lineWidth += entry.$2.width;
      }
      if (lineWidth + 2.0 + item.$2.width <= titleMaxWidth) {
        line.add(item);
      } else {
        lines.add([item]);
      }
    }
    double lineY = 0.0;
    for (final line in lines) {
      double lineHeight = 0.0;
      for (final entry in line) {
        lineHeight = math.max(lineHeight, entry.$2.height);
      }
      double x = 0.0;
      for (final entry in line) {
        final (slot, itemSize) = entry;
        _tileRects[slot] = Rect.fromLTWH(
          titleX + x,
          lineY + (lineHeight - itemSize.height) / 2.0,
          itemSize.width,
          itemSize.height,
        );
        x += itemSize.width + 2.0;
      }
      lineY += lineHeight + 1.0;
    }
    final double titleHeight = lines.isEmpty ? 0.0 : lineY - 1.0;
    final double tileBoxHeight = math.max(
      minTileHeight,
      titleHeight + 2.0 * minVerticalPadding,
    );
    final double titleY = (tileBoxHeight - titleHeight) / 2.0;
    for (final line in lines) {
      for (final entry in line) {
        final slot = entry.$1;
        _tileRects[slot] = _tileRects[slot].shift(Offset(0.0, titleY));
      }
    }
    _tileRects[_avatarSlot] = Rect.fromLTWH(
      padStart,
      (tileBoxHeight - avatar.height) / 2.0,
      avatar.width,
      avatar.height,
    );
    final double trailingY = (tileBoxHeight - trailingHeight) / 2.0;
    _tileRects[_lastOnlineSlot] = Rect.fromLTWH(
      trailingX,
      trailingY + (trailingHeight - lastOnline.height) / 2.0,
      lastOnline.width,
      lastOnline.height,
    );
    _tileRects[_scoreSlot] = Rect.fromLTWH(
      trailingX + lastOnline.width + 4.0,
      trailingY + (trailingHeight - score.height) / 2.0,
      score.width,
      score.height,
    );
    tileHeight = tileBoxHeight;
  }

  Rect _interpolatedRect(int slot, double t) {
    final Rect gridRect = _gridRects[slot];
    final Rect tileRect = _tileRects[slot];
    switch (slot) {
      case _waveSlot:
      case _seasonScoreSlot:
        return gridRect;
      case _scoreSlot:
        return tileRect;
      case _seasonRankSlot:
        return hasSeasonRank ? _lerpRect(gridRect, tileRect, t) : gridRect;
      case _hellRankSlot:
        return hasHellRank ? _lerpRect(gridRect, tileRect, t) : gridRect;
      case _rewardSlot:
        return hasReward ? _lerpRect(gridRect, tileRect, t) : Rect.zero;
      default:
        return _lerpRect(gridRect, tileRect, t);
    }
  }

  Rect _lerpRect(Rect a, Rect b, double t) {
    return Rect.fromLTRB(
      a.left + (b.left - a.left) * t,
      a.top + (b.top - a.top) * t,
      a.right + (b.right - a.right) * t,
      a.bottom + (b.bottom - a.bottom) * t,
    );
  }

  @override
  void performLayout() {
    switch (layoutPass) {
      case _MorphPass.measure:
        _layoutEndpoint(grid: true, width: gridWidth);
        _layoutEndpoint(grid: false, width: tileWidth);
        size = constraints.constrain(
          Size(math.max(gridWidth, tileWidth), math.max(gridHeight, tileHeight)),
        );
      case _MorphPass.morph:
        _layoutMorph();
    }
  }

  void _layoutMorph() {
    final List<RenderBox> children = getChildrenAsList();
    final Size target = constraints.biggest;
    final double t = progress.clamp(0.0, 1.0);
    for (var i = 0; i < _slotCount; i++) {
      final RenderBox child = children[i];
      final parentData = child.parentData! as _MorphParentData;
      if (i == _inkSlot) {
        child.layout(BoxConstraints.tight(target), parentUsesSize: true);
        parentData.offset = Offset.zero;
        continue;
      }
      final Rect rect = _interpolatedRect(i, t);
      if (i == _nameSlot) {
        child.layout(
          BoxConstraints(
            minWidth: rect.width,
            maxWidth: rect.width,
          ),
          parentUsesSize: true,
        );
      } else {
        child.layout(const BoxConstraints(), parentUsesSize: true);
      }
      parentData.offset = rect.topLeft;
    }
    size = constraints.constrain(target);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return;
    final card = RRect.fromRectAndRadius(
      offset & size,
      const Radius.circular(UIs.cardRadiusValue),
    );
    context.canvas.drawRRect(card, Paint()..color = cardColor);
    final List<RenderBox> children = getChildrenAsList();
    // 涟漪画在卡片底色之上、内容之下
    final RenderBox ink = children[_inkSlot];
    final inkData = ink.parentData! as _MorphParentData;
    context.paintChild(ink, offset + inkData.offset);
    for (var i = 0; i < _slotCount; i++) {
      if (i == _inkSlot) continue;
      final RenderBox child = children[i];
      final parentData = child.parentData! as _MorphParentData;
      context.paintChild(child, offset + parentData.offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}
