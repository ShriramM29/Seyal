// UI_SPEC.md Section 6 â€” NeuInput with 4 states: default, focused, error, disabled.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/neu_decoration.dart';

/// Neumorphic text input field. Inset shadow by default, deeper on focus.
/// Error state shows errorTextColor border and text below.
class NeuInput extends StatefulWidget {
  final String? label;
  final String? hintText;
  final String? errorText;
  final TextEditingController? controller;
  final bool multiline;
  final bool disabled;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final String? initialValue;
  final bool readOnly;
  final Widget? trailing;
  final int? maxLines;
  final int? maxLength;

  const NeuInput({
    super.key,
    this.label,
    this.hintText,
    this.errorText,
    this.controller,
    this.multiline = false,
    this.disabled = false,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.onTap,
    this.focusNode,
    this.initialValue,
    this.readOnly = false,
    this.trailing,
    this.maxLines,
    this.maxLength,
  });

  @override
  State<NeuInput> createState() => _NeuInputState();
}

class _NeuInputState extends State<NeuInput> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChange);
    }
    super.dispose();
  }

  void _onFocusChange() {
    setState(() => _isFocused = _focusNode.hasFocus);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = _tokensFromContext(context);
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    NeuStyle style;
    if (_isFocused) {
      style = NeuStyle.inset;
    } else if (hasError) {
      style = NeuStyle.inset;
    } else {
      style = NeuStyle.subtle;
    }

    return Opacity(
      opacity: widget.disabled ? 0.4 : 1.0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.label != null) ...[
            Text(
              widget.label!,
              style: TextStyle(
                color: tokens.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
          ],
          Container(
            constraints: BoxConstraints(
              minHeight: widget.multiline ? 80 : 52,
            ),
            decoration: hasError
                ? neuDecoration(
                    tokens: tokens,
                    style: style,
                    radius: 20,
                  ).copyWith(
                    border: Border.all(
                      color: tokens.errorTextColor,
                      width: 1.5,
                    ),
                  )
                : neuDecoration(tokens: tokens, style: style, radius: 20),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    maxLines: widget.multiline ? widget.maxLines : 1,
                    minLines: widget.multiline ? 3 : 1,
                    keyboardType: widget.multiline
                        ? TextInputType.multiline
                        : widget.keyboardType,
                    inputFormatters: widget.inputFormatters,
                    onChanged: widget.onChanged,
                    onTap: widget.onTap,
                    readOnly: widget.disabled || widget.readOnly,
                    maxLength: widget.maxLength,
                    style: TextStyle(
                      color: tokens.textPrimary,
                      fontSize: 15,
                    ),
                    cursorColor: tokens.textPrimary,
                    decoration: InputDecoration(
                      hintText: widget.hintText,
                      hintStyle: TextStyle(
                        color: tokens.textMuted,
                        fontSize: 15,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      counterText: '',
                    ),
                  ),
                ),
                if (widget.trailing != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: widget.trailing!,
                  ),
                ],
              ],
            ),
          ),
          if (hasError) ...[
            const SizedBox(height: 4),
            Text(
              widget.errorText!,
              style: TextStyle(
                color: tokens.errorTextColor,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  static AppColorTokens _tokensFromContext(BuildContext context) {
    return Theme.of(context).extension<AppColorTokens>()!;
  }
}

extension BoxDecorationCopyWith on BoxDecoration {
  BoxDecoration copyWith({
    Color? color,
    DecorationImage? image,
    Border? border,
    BorderRadius? borderRadius,
    List<BoxShadow>? boxShadow,
    Gradient? gradient,
    BlendMode? backgroundBlendMode,
    BoxShape? shape,
  }) {
    return BoxDecoration(
      color: color ?? this.color,
      image: image ?? this.image,
      border: border ?? this.border,
      borderRadius: borderRadius ?? this.borderRadius,
      boxShadow: boxShadow ?? this.boxShadow,
      gradient: gradient ?? this.gradient,
      backgroundBlendMode: backgroundBlendMode ?? this.backgroundBlendMode,
      shape: shape ?? this.shape,
    );
  }
}
