import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Groups focus, applies overscan margins and routes remote commands.
///
/// Place this inside a route. Omit [onBack] to let the platform pop the
/// current route, or exit at the root. Nested scopes get first refusal.
class CouchScreen extends StatelessWidget {
  const CouchScreen({
    super.key,
    required this.child,
    this.onBack,
    this.onPlayPause,
    this.onNext,
    this.onPrevious,
    this.inset = .05,
  }) : assert(inset >= 0 && inset < .5);

  final Widget child;
  final VoidCallback? onBack, onPlayPause, onNext, onPrevious;

  /// Fraction of each screen dimension reserved on each edge.
  final double inset;

  KeyEventResult _remote(FocusNode _, KeyEvent event) {
    final command = switch (event.logicalKey) {
      LogicalKeyboardKey.goBack ||
      LogicalKeyboardKey.escape ||
      LogicalKeyboardKey.gameButtonB => onBack,
      LogicalKeyboardKey.mediaPlayPause => onPlayPause,
      LogicalKeyboardKey.mediaTrackNext ||
      LogicalKeyboardKey.mediaFastForward => onNext,
      LogicalKeyboardKey.mediaTrackPrevious ||
      LogicalKeyboardKey.mediaRewind => onPrevious,
      _ => null,
    };
    if (command == null) return KeyEventResult.ignored;
    if (event is KeyDownEvent) command();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return PopScope<Object?>(
      canPop: onBack == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) onBack?.call();
      },
      child: FocusTraversalGroup(
        child: Focus(
          canRequestFocus: false,
          onKeyEvent: _remote,
          child: SafeArea(
            minimum: EdgeInsets.symmetric(
              horizontal: size.width * inset,
              vertical: size.height * inset,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A horizontal row that scrolls focused controls into view.
class CouchShelf extends StatelessWidget {
  const CouchShelf({super.key, required this.children, this.gap = 16});
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.all(6),
    child: Row(spacing: gap, children: children),
  );
}

/// Scales a fixed TV composition uniformly inside bounded screen constraints.
/// Use a responsive layout instead for long text or variable aspect ratios.
class CouchCanvas extends StatelessWidget {
  const CouchCanvas({
    super.key,
    required this.child,
    this.size = const Size(1120, 630),
  });
  final Widget child;
  final Size size;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: FittedBox(
      child: SizedBox.fromSize(size: size, child: child),
    ),
  );
}
