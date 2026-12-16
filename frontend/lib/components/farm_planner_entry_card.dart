import 'package:flutter/material.dart';

import '../constants/theme.dart';
import '../l10n/app_localizations.dart';

class FarmPlannerEntryCard extends StatefulWidget {
  const FarmPlannerEntryCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<FarmPlannerEntryCard> createState() => _FarmPlannerEntryCardState();
}

class _FarmPlannerEntryCardState extends State<FarmPlannerEntryCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.008 : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: AppTheme.isDark(context)
                      ? [AppTheme.darkElevatedSurface, AppTheme.darkSurface]
                      : [Colors.white, const Color(0xFFF0F8F2)],
                ),
                border: Border.all(
                  color: _hovered
                      ? AppTheme.freshLeafGreen.withValues(alpha: 0.75)
                      : AppTheme.borderColor(context),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.forestGreen.withValues(alpha: _hovered ? 0.12 : 0.055),
                    blurRadius: _hovered ? 22 : 14,
                    offset: Offset(0, _hovered ? 9 : 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppTheme.forestGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Icon(
                      Icons.calendar_month_rounded,
                      color: AppTheme.forestGreen,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.farmPlannerTitle,
                          style: TextStyle(
                            color: AppTheme.textPrimary(context),
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.farmPlannerSubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppTheme.textSecondary(context),
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppTheme.forestGreen,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
