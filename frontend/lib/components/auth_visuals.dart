import 'package:flutter/material.dart';

import '../constants/theme.dart';

class AuthLogoGlow extends StatefulWidget {
  const AuthLogoGlow({super.key, this.size = 92});

  final double size;

  @override
  State<AuthLogoGlow> createState() => _AuthLogoGlowState();
}

class _AuthLogoGlowState extends State<AuthLogoGlow> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final active = _hovered || _pressed;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: active && !reduceMotion ? 1.035 : 1,
          duration: Duration(milliseconds: reduceMotion ? 0 : 220),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: Duration(milliseconds: reduceMotion ? 0 : 260),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.surfaceCard(context),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.borderColor(context)),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryDarkGreen.withValues(
                    alpha: active
                        ? 0.28
                        : (AppTheme.isDark(context) ? 0.20 : 0.10),
                  ),
                  blurRadius: active ? 28 : 18,
                  spreadRadius: active ? 3 : 0,
                  offset: const Offset(0, 6),
                ),
                if (active)
                  BoxShadow(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.16),
                    blurRadius: 34,
                    spreadRadius: 5,
                  ),
              ],
            ),
            child: Image.asset(
              'assets/images/agriai_logo.png',
              width: widget.size,
              height: widget.size,
            ),
          ),
        ),
      ),
    );
  }
}

class AuthAnimatedFieldIcon extends StatelessWidget {
  const AuthAnimatedFieldIcon({
    super.key,
    required this.icon,
    required this.focusNode,
  });

  final IconData icon;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: focusNode,
      builder: (context, _) {
        final focused = focusNode.hasFocus;
        return SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: focused
                    ? AppTheme.surfaceTint(context)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(
                    begin: AppTheme.textSecondary(context),
                    end: focused
                        ? AppTheme.accentOnSurface(context)
                        : AppTheme.textSecondary(context),
                  ),
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  builder: (context, color, _) => AnimatedRotation(
                    turns: focused ? 0.012 : 0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    child: AnimatedScale(
                      scale: focused ? 1.10 : 1,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutBack,
                      child: Icon(icon, color: color, size: 22),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
