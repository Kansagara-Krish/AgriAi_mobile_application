import 'package:flutter/material.dart';

class AnimatedPageContent extends StatelessWidget {
  const AnimatedPageContent({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 360),
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, progress, child) => Opacity(
        opacity: progress,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - progress)),
          child: child,
        ),
      ),
    );
  }
}
