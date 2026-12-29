import 'package:flutter/material.dart';

import '../constants/theme.dart';

enum DiagnosticCardType { leafVision, soilAnalytics, multimodalAdvisory }

class DiagnosticToolCard extends StatefulWidget {
  final String title;
  final String description;
  final DiagnosticCardType cardType;
  final VoidCallback onTap;

  const DiagnosticToolCard({
    super.key,
    required this.title,
    required this.description,
    required this.cardType,
    required this.onTap,
  });

  @override
  State<DiagnosticToolCard> createState() => _DiagnosticToolCardState();
}

class _DiagnosticToolCardState extends State<DiagnosticToolCard> {
  bool _isPressed = false;

  Color get _accentColor {
    switch (widget.cardType) {
      case DiagnosticCardType.leafVision:
        return AppTheme.forestGreen;
      case DiagnosticCardType.soilAnalytics:
        return AppTheme.soilGold;
      case DiagnosticCardType.multimodalAdvisory:
        return AppTheme.tealAccent;
    }
  }

  Color _iconBgColor(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    switch (widget.cardType) {
      case DiagnosticCardType.leafVision:
        return isDark ? const Color(0xFF213627) : const Color(0xFFE8F5EE);
      case DiagnosticCardType.soilAnalytics:
        return isDark ? const Color(0xFF332B1D) : const Color(0xFFFBF4E6);
      case DiagnosticCardType.multimodalAdvisory:
        return isDark ? const Color(0xFF1A3331) : const Color(0xFFE0F4F2);
    }
  }

  IconData get _toolIcon => switch (widget.cardType) {
    DiagnosticCardType.leafVision => Icons.document_scanner_outlined,
    DiagnosticCardType.soilAnalytics => Icons.science_outlined,
    DiagnosticCardType.multimodalAdvisory => Icons.analytics_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard(context),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppTheme.borderColor(context), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: _accentColor.withValues(alpha: _isPressed ? 0.04 : 0.075),
              blurRadius: _isPressed ? 10 : 18,
              offset: Offset(0, _isPressed ? 3 : 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onHighlightChanged: (highlighted) {
              setState(() => _isPressed = highlighted);
            },
            onTap: widget.onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 122),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Icon container with soft tinted background
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: _iconBgColor(context),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      alignment: Alignment.center,
                      child: Icon(_toolIcon, size: 31, color: _accentColor),
                    ),
                    const SizedBox(width: 14),
                    // Titles and descriptions
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16.5,
                              letterSpacing: -0.2,
                              color: AppTheme.textPrimary(context),
                              height: 1.18,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.description,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.8,
                              color: AppTheme.textSecondary(context),
                              height: 1.34,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Aligned circular arrow button
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _accentColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: _accentColor.withValues(alpha: 0.28),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 22,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
