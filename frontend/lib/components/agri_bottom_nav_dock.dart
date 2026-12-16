import 'package:flutter/material.dart';

import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import 'tap_feedback.dart';

class AgriBottomNavDock extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final bool hasUnseenHistory;

  const AgriBottomNavDock({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    this.hasUnseenHistory = false,
  });

  @override
  State<AgriBottomNavDock> createState() => _AgriBottomNavDockState();
}

class _AgriBottomNavDockState extends State<AgriBottomNavDock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScaleAnimation;
  late final Animation<double> _pulseOpacityAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );

    _pulseScaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _pulseOpacityAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimationState();
  }

  @override
  void didUpdateWidget(covariant AgriBottomNavDock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hasUnseenHistory != oldWidget.hasUnseenHistory) {
      _syncAnimationState();
    }
  }

  void _syncAnimationState() {
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.hasUnseenHistory && !disableAnimations) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      if (_pulseController.isAnimating) {
        _pulseController.stop();
        _pulseController.reset();
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    bool showRedDot = false,
  }) {
    final isSelected = widget.currentIndex == index;
    final isDark = AppTheme.isDark(context);

    final activeColor = isDark ? AppTheme.darkAccent : AppTheme.forestGreen;
    final inactiveColor = isDark
        ? const Color(0xFF9FB0A5)
        : const Color(0xFF7A8880);
    final inactiveLabelColor = isDark
        ? const Color(0xFF9FB0A5)
        : const Color(0xFF6B7A72);

    return Expanded(
      child: Semantics(
        selected: isSelected,
        label: label,
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => widget.onTabSelected(index),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon with smooth scale, color transition, and red dot
                Container(
                  height: 36,
                  alignment: Alignment.center,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      AnimatedScale(
                        scale: isSelected ? 1.12 : 1.0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        child: TweenAnimationBuilder<Color?>(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOutCubic,
                          tween: ColorTween(
                            begin: isSelected ? inactiveColor : activeColor,
                            end: isSelected ? activeColor : inactiveColor,
                          ),
                          builder: (context, color, _) {
                            return TapFeedback(
                              child: Icon(icon, size: 24, color: color),
                            );
                          },
                        ),
                      ),
                      if (showRedDot)
                        Positioned(
                          top: -2,
                          right: -5,
                          child: AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _pulseScaleAnimation.value,
                                child: Opacity(
                                  opacity: _pulseOpacityAnimation.value,
                                  child: child,
                                ),
                              );
                            },
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE53935),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x80E53935),
                                    blurRadius: 5,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                // Adaptive label with smooth color & weight transition
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected ? activeColor : inactiveLabelColor,
                        letterSpacing: -0.2,
                      ),
                      child: Text(label, maxLines: 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final homeLabel = l10n?.navHome ?? 'Dashboard';
    final diseaseLabel = l10n?.navDisease ?? 'Leaf Vision';
    final advisoryLabel = l10n?.navIntegrated ?? 'Integrated Advisory';
    final historyLabel = l10n?.navHistory ?? 'History';

    final isDark = AppTheme.isDark(context);
    return Container(
      decoration: BoxDecoration(
        // A soft sage surface separates the dock from page content without
        // creating the opaque white strip that looked heavy on mobile.
        color: isDark ? const Color(0xFF19251E) : const Color(0xFFEAF2EC),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: isDark ? const Color(0xFF344B3C) : const Color(0xFFC9D9CD),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.36)
                : AppTheme.forestGreen.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.06),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double totalWidth = constraints.maxWidth;
          final double itemWidth = totalWidth / 4;
          final double indicatorWidth = (itemWidth * 0.74).clamp(50.0, 72.0);
          const double indicatorHeight = 36.0;
          final double indicatorLeft =
              widget.currentIndex * itemWidth +
              (itemWidth - indicatorWidth) / 2;

          return Stack(
            children: [
              // Smooth traveling rounded light-green active indicator
              AnimatedPositioned(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOutCubic,
                left: indicatorLeft,
                top: 6.0,
                width: indicatorWidth,
                height: indicatorHeight,
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF2D4B37)
                        : const Color(0xFFD5EBDD),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF45664F)
                          : const Color(0xFFB7D1BF),
                      width: 0.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.forestGreen.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              // Navigation row on top of the moving indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(
                    index: 0,
                    icon: Icons.dashboard_rounded,
                    label: homeLabel,
                  ),
                  _buildNavItem(
                    index: 1,
                    icon: Icons.center_focus_strong_rounded,
                    label: diseaseLabel,
                  ),
                  _buildNavItem(
                    index: 2,
                    icon: Icons.hub_rounded,
                    label: advisoryLabel,
                  ),
                  _buildNavItem(
                    index: 3,
                    icon: Icons.history_rounded,
                    label: historyLabel,
                    showRedDot: widget.hasUnseenHistory,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
