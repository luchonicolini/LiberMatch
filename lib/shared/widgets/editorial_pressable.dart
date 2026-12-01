import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';

/// Tactile feedback intensity triggered on [EditorialPressable] activation.
enum EditorialHaptic { none, selection, light, medium }

/// House tactile control that replaces generic Material ink ripples with a
/// subtle physical press (scale + vertical sink), optional haptic feedback,
/// keyboard activation, and screen-reader semantics.
class EditorialPressable extends StatefulWidget {
  const EditorialPressable({
    required this.child,
    this.onPressed,
    this.enabled = true,
    this.semanticLabel,
    this.selected,
    this.haptic = EditorialHaptic.light,
    this.pressScale = 0.972,
    this.pressSink = 1.0,
    this.borderRadius,
    this.minSize,
    super.key,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final bool enabled;
  final String? semanticLabel;
  final bool? selected;
  final EditorialHaptic haptic;
  final double pressScale;
  final double pressSink;
  final BorderRadius? borderRadius;
  final Size? minSize;

  @override
  State<EditorialPressable> createState() => _EditorialPressableState();
}

class _EditorialPressableState extends State<EditorialPressable> {
  bool _pressed = false;
  bool _focused = false;

  bool get _interactive => widget.enabled && widget.onPressed != null;

  void _trigger() {
    if (!_interactive) return;
    switch (widget.haptic) {
      case EditorialHaptic.none:
        break;
      case EditorialHaptic.selection:
        HapticFeedback.selectionClick();
      case EditorialHaptic.light:
        HapticFeedback.lightImpact();
      case EditorialHaptic.medium:
        HapticFeedback.mediumImpact();
    }
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.resolve(context, AppMotion.press);
    final isPressed = _pressed && _interactive;

    Widget content = widget.child;
    if (widget.minSize != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.minSize!.width,
          minHeight: widget.minSize!.height,
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: content),
      );
    }

    if (_focused && _interactive) {
      content = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius ?? BorderRadius.circular(14),
          border: Border.all(color: AppColors.deepViolet, width: 2),
        ),
        child: content,
      );
    }

    Widget animated = AnimatedOpacity(
      duration: duration,
      opacity: widget.enabled ? 1.0 : 0.45,
      child: AnimatedContainer(
        duration: duration,
        curve: AppMotion.pressCurve,
        transformAlignment: Alignment.center,
        transform: Matrix4.identity()
          ..translateByDouble(0, isPressed ? widget.pressSink : 0, 0, 1)
          ..scaleByDouble(
            isPressed ? widget.pressScale : 1.0,
            isPressed ? widget.pressScale : 1.0,
            1.0,
            1.0,
          ),
        child: content,
      ),
    );

    if (widget.semanticLabel != null || widget.selected != null) {
      animated = Semantics(
        button: true,
        enabled: _interactive,
        selected: widget.selected,
        label: widget.semanticLabel,
        child: animated,
      );
    }

    return FocusableActionDetector(
      enabled: _interactive,
      mouseCursor: _interactive
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onShowFocusHighlight: (focused) {
        if (_focused != focused) {
          setState(() => _focused = focused);
        }
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            _trigger();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _interactive ? (_) => setState(() => _pressed = true) : null,
        onTapUp: _interactive ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: _interactive
            ? () => setState(() => _pressed = false)
            : null,
        onTap: _interactive ? _trigger : null,
        child: animated,
      ),
    );
  }
}
