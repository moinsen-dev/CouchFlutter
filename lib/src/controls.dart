import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Makes an existing non-interactive widget a remote and touch target.
///
/// The focus border never changes the child's geometry. Use [focusNode]
/// when another view needs to restore focus to this item.
class CouchButton extends StatefulWidget {
  const CouchButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.autofocus = false,
    this.focusNode,
    this.onFocusChange,
    this.label,
    this.focusColor = const Color(0xffffbd59),
    this.radius = 16,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final bool autofocus;
  final FocusNode? focusNode;
  final ValueChanged<bool>? onFocusChange;
  final String? label;
  final Color focusColor;
  final double radius;

  @override
  State<CouchButton> createState() => _CouchButtonState();
}

class _CouchButtonState extends State<CouchButton> {
  bool _focused = false;

  void _focus(bool value) {
    setState(() => _focused = value);
    widget.onFocusChange?.call(value);
    if (!value) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _focused) {
        Scrollable.ensureVisible(
          context,
          alignment: .5,
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOut,
        );
      }
    });
  }

  KeyEventResult _activate(FocusNode _, KeyEvent event) {
    if (widget.onPressed == null ||
        !const [
          LogicalKeyboardKey.enter,
          LogicalKeyboardKey.numpadEnter,
          LogicalKeyboardKey.select,
          LogicalKeyboardKey.space,
          LogicalKeyboardKey.gameButtonA,
        ].contains(event.logicalKey)) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) widget.onPressed!();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Focus(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      canRequestFocus: enabled,
      onFocusChange: _focus,
      onKeyEvent: _activate,
      child: Semantics(
        label: widget.label,
        button: true,
        enabled: enabled,
        focused: _focused,
        onTap: widget.onPressed,
        excludeSemantics: widget.label != null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            foregroundDecoration: BoxDecoration(
              border: Border.all(
                width: 3,
                color: _focused && enabled
                    ? widget.focusColor
                    : const Color(0x00000000),
              ),
              borderRadius: BorderRadius.circular(widget.radius),
            ),
            child: Opacity(opacity: enabled ? 1 : .45, child: widget.child),
          ),
        ),
      ),
    );
  }
}
