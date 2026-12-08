import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../screens/main_navigation_shell.dart';

class AgriAdaptiveSliverHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onMenuPressed;
  final bool showBackButton;
  final List<Widget>? actions;
  final double expandedHeight;
  final double collapsedHeight;

  const AgriAdaptiveSliverHeader({
    super.key,
    required this.title,
    this.onMenuPressed,
    this.showBackButton = false,
    this.actions,
    this.expandedHeight = 96.0,
    this.collapsedHeight = 62.0,
  });

  Widget _buildBackendStatus(
    BuildContext context,
    bool isOnline,
    AppLocalizations? l10n,
  ) {
    return Semantics(
      label: isOnline
          ? (l10n?.settingsConnOnline ?? 'Online')
          : (l10n?.settingsConnOffline ?? 'Offline'),
      button: true,
      child: InkWell(
        onTap: () async {
          final provider = context.read<AppProvider>();
          await provider.checkConnection();
          if (!context.mounted) return;
          final online = provider.isServerOnline;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                online
                    ? (l10n?.settingsConnOnline ??
                          'Connected to AgriAI Backend')
                    : (l10n?.settingsConnOffline ??
                          'Backend Offline - Working via Local Cache'),
              ),
              backgroundColor: online
                  ? AppTheme.primaryGreen
                  : AppTheme.alertRed,
              duration: const Duration(seconds: 2),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isOnline
                ? Colors.white.withValues(alpha: 0.14)
                : const Color(0xFFE53935).withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isOnline
                  ? Colors.white.withValues(alpha: 0.25)
                  : const Color(0xFFE53935).withValues(alpha: 0.6),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                color: isOnline
                    ? const Color(0xFFC8E6C9)
                    : const Color(0xFFFF8A80),
                size: 18,
              ),
              if (!isOnline) ...[
                const SizedBox(width: 5),
                const Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isOnline = provider.isServerOnline;
    final l10n = AppLocalizations.of(context);
    final isDark = AppTheme.isDark(context);

    return SliverAppBar(
      pinned: true,
      elevation: 2,
      shadowColor: (isDark ? AppTheme.darkAccent : AppTheme.forestGreen)
          .withValues(alpha: 0.22),
      expandedHeight: expandedHeight,
      toolbarHeight: collapsedHeight,
      backgroundColor: isDark ? AppTheme.darkSurface : const Color(0xFF145B44),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(22),
          bottomRight: Radius.circular(22),
        ),
      ),
      leading: Semantics(
        button: true,
        label: showBackButton ? 'Back' : 'Menu',
        child: IconButton(
          tooltip: showBackButton ? 'Back' : 'Menu',
          icon: Icon(
            showBackButton ? Icons.arrow_back_rounded : Icons.menu_rounded,
            color: Colors.white,
            size: 28,
          ),
          onPressed: () {
            if (onMenuPressed != null) {
              onMenuPressed!();
            } else if (showBackButton) {
              Navigator.of(context).maybePop();
            } else {
              final shell = MainNavigationShell.maybeOf(context);
              if (shell != null) {
                shell.openDrawer();
              } else {
                Scaffold.maybeOf(context)?.openDrawer();
              }
            }
          },
        ),
      ),
      actions: [
        ...?actions,
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: _buildBackendStatus(context, isOnline, l10n),
        ),
      ],
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final topPadding = MediaQuery.paddingOf(context).top;
          final maxH = expandedHeight + topPadding;
          final minH = collapsedHeight + topPadding;
          final currentH = constraints.maxHeight;
          final progress = maxH > minH
              ? ((maxH - currentH) / (maxH - minH)).clamp(0.0, 1.0)
              : 0.0;
          final expandedOpacity = (1.0 - progress * 2.2).clamp(0.0, 1.0);

          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF145B44), Color(0xFF0F4735)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(22),
                bottomRight: Radius.circular(22),
              ),
            ),
            alignment: Alignment.bottomLeft,
            padding: EdgeInsets.only(left: 56, right: 16, bottom: 8),
            child: expandedOpacity > 0.01
                ? Opacity(
                    opacity: expandedOpacity,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}
