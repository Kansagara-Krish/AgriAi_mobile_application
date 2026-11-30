import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';

class ConnectionStatusBadge extends StatelessWidget {
  final bool showLabel;
  const ConnectionStatusBadge({super.key, this.showLabel = true});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isOnline = provider.isServerOnline;
    final l10n = AppLocalizations.of(context)!;

    final dotColor = isOnline ? AppTheme.accentLeaf : AppTheme.alertRed;
    final labelText = isOnline
        ? l10n.settingsConnOnline
        : l10n.settingsConnOffline;

    return GestureDetector(
      onTap: () {
        provider.checkConnection();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isOnline
                  ? '${l10n.settingsConnOnline}: ${provider.baseUrl}'
                  : '${l10n.settingsConnOffline}: ${provider.baseUrl}. ${l10n.navSettings}.',
            ),
            backgroundColor: isOnline
                ? AppTheme.primaryGreen
                : AppTheme.alertRed,
            duration: const Duration(seconds: 2),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: dotColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: dotColor.withValues(alpha: 0.5), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            if (showLabel) ...[
              const SizedBox(width: 6),
              Text(
                labelText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: dotColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
