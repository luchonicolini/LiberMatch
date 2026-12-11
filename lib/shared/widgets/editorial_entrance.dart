import 'package:flutter/material.dart';

/// Staggered editorial entrance transition (fade + subtle upward slide) that
/// automatically disables itself when the user prefers reduced motion.
class EditorialEntrance extends StatefulWidget {
  const EditorialEntrance({
    super.key,
    required this.index,
    required this.child,
    this.stepDelay = const Duration(milliseconds: 45),
    this.duration = const Duration(milliseconds: 280),
  });

  final int index;
  final Widget child;
  final Duration stepDelay;
  final Duration duration;

  @override
  State<EditorialEntrance> createState() => _EditorialEntranceState();
}

class _EditorialEntranceState extends State<EditorialEntrance> {
  bool _visible = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _visible = true;
      return;
    }
    Future<void>.delayed(widget.stepDelay * widget.index, () {
      if (mounted) {
        setState(() => _visible = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    return AnimatedOpacity(
      opacity: _visible ? 1.0 : 0.0,
      duration: widget.duration,
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.03),
        duration: widget.duration,
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
