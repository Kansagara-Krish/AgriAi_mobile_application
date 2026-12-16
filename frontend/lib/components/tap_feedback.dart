import 'package:flutter/material.dart';

/// Adds a small press and settle motion without taking over its parent's tap.
class TapFeedback extends StatefulWidget {
  const TapFeedback({super.key, required this.child});

  final Widget child;

  @override
  State<TapFeedback> createState() => _TapFeedbackState();
}

class _TapFeedbackState extends State<TapFeedback> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedRotation(
        turns: _pressed && !reduceMotion ? 0.02 : 0,
        duration: Duration(milliseconds: reduceMotion ? 0 : 120),
        curve: Curves.easeOutCubic,
        child: AnimatedScale(
          scale: _pressed && !reduceMotion ? 1.12 : 1,
          duration: Duration(milliseconds: reduceMotion ? 0 : 140),
          curve: Curves.easeOutBack,
          child: widget.child,
        ),
      ),
    );
  }
}
