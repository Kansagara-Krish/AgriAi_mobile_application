import 'package:flutter/material.dart';

import '../constants/theme.dart';

class AgriHeaderBackButton extends StatelessWidget {
  const AgriHeaderBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    if (!navigator.canPop()) return const SizedBox(width: 56);

    final appBarForeground = AppBarTheme.of(context).foregroundColor;
    final isOnDarkHeader =
        appBarForeground == Colors.white ||
        Theme.of(context).brightness == Brightness.dark;
    final foreground = isOnDarkHeader
        ? Colors.white
        : AppTheme.primaryDarkGreen;
    final background = isOnDarkHeader
        ? Colors.white.withValues(alpha: 0.13)
        : AppTheme.surfaceTint(context);
    final border = isOnDarkHeader
        ? Colors.white.withValues(alpha: 0.20)
        : AppTheme.borderColor(context);

    return Center(
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
        ),
        child: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: navigator.maybePop,
          padding: EdgeInsets.zero,
          icon: Icon(Icons.arrow_back_rounded, color: foreground, size: 22),
        ),
      ),
    );
  }
}
