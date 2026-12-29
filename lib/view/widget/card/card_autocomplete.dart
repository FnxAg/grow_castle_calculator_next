import 'package:flutter/services.dart';
import 'package:grow_castle_calculator_next/view/widget/card/card_field.dart';
import 'package:material_ui/material_ui.dart';

/// 卡片联想输入框
class CardAutocomplete<T extends Object> extends StatefulWidget {
  const CardAutocomplete({
    super.key,
    required this.title,
    required this.controller,
    required this.optionsBuilder,
    required this.displayStringForOption,
    required this.optionBuilder,
    this.focusNode,
    this.helperText,
    this.trailing,
    this.keyboardType,
    this.inputFormatters,
    this.onSelected,
    this.onChanged,
    this.enabled = true,
    this.maxMenuHeight = 240.0,
  });

  final String title;
  final TextEditingController controller;
  final FocusNode? focusNode;

  /// 根据当前输入返回候选列表；返回空列表时不显示候选面板
  final Iterable<T> Function(TextEditingValue value) optionsBuilder;

  /// 选中候选后填入输入框的文本
  final String Function(T option) displayStringForOption;

  /// 单个候选的显示内容
  final Widget Function(BuildContext context, T option) optionBuilder;
  final String? helperText;
  final TextInputType? keyboardType;
  final Widget? trailing;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<T>? onSelected;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final double maxMenuHeight;

  @override
  State<CardAutocomplete<T>> createState() => _CardAutocompleteState<T>();
}

class _CardAutocompleteState<T extends Object>
    extends State<CardAutocomplete<T>> {
  final LayerLink _link = LayerLink();
  final OverlayPortalController _overlay = OverlayPortalController();

  FocusNode? _internalFocusNode;
  List<T> _options = const [];
  double _fieldWidth = 0.0;
  bool _selecting = false;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
    widget.controller.addListener(_onTextChanged);
    _options = widget.optionsBuilder(
      widget.controller.value,
    ).toList(growable: false);
  }

  @override
  void didUpdateWidget(covariant CardAutocomplete<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      widget.controller.addListener(_onTextChanged);
      _refreshOptions(show: _focusNode.hasFocus);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(
        _onFocusChanged,
      );
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      }
      _focusNode.addListener(_onFocusChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    (widget.focusNode ?? _internalFocusNode)?.removeListener(_onFocusChanged);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      _refreshOptions(show: true);
    } else {
      _hide();
    }
  }

  void _onTextChanged() {
    if (_selecting) return;
    _refreshOptions(show: true);
  }

  void _show() {
    _refreshOptions(show: true);
  }

  void _refreshOptions({required bool show}) {
    final options = widget.optionsBuilder(
      widget.controller.value,
    ).toList(growable: false);
    _options = options;
    if (mounted) setState(() {});
    if (show && _focusNode.hasFocus && options.isNotEmpty) {
      if (!_overlay.isShowing) _overlay.show();
    } else if (_overlay.isShowing) {
      _overlay.hide();
    }
  }

  void _hide() {
    if (_overlay.isShowing) _overlay.hide();
  }

  void _select(T option) {
    _selecting = true;
    final text = widget.displayStringForOption(option);
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    widget.onSelected?.call(option);
    _selecting = false;
    _hide();
  }

  Widget _buildOverlay(BuildContext context) {
    if (_options.isEmpty || _fieldWidth <= 0) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return CompositedTransformFollower(
      link: _link,
      showWhenUnlinked: false,
      targetAnchor: Alignment.bottomLeft,
      followerAnchor: Alignment.topLeft,
      offset: const Offset(0.0, 4.0),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: _fieldWidth,
          child: TextFieldTapRegion(
            child: Material(
              elevation: 4.0,
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(12.0),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: widget.maxMenuHeight),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  shrinkWrap: true,
                  itemCount: _options.length,
                  itemBuilder: (context, index) {
                    final option = _options[index];
                    return InkWell(
                      onTap: () => _select(option),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 12.0,
                        ),
                        child: widget.optionBuilder(context, option),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _fieldWidth = constraints.maxWidth;
        return OverlayPortal(
          controller: _overlay,
          overlayChildBuilder: _buildOverlay,
          child: CompositedTransformTarget(
            link: _link,
            child: CardField(
              title: widget.title,
              controller: widget.controller,
              focusNode: _focusNode,
              helperText: widget.helperText,
              keyboardType: widget.keyboardType,
              trailing: widget.trailing,
              inputFormatters: widget.inputFormatters,
              enabled: widget.enabled,
              onChanged: widget.onChanged,
              onTap: _show,
            ),
          ),
        );
      },
    );
  }
}
