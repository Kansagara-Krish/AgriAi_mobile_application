import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import 'agri_confirm_dialog.dart';
import '../screens/crop_library_screen.dart';
import '../screens/chat_screen.dart';
import '../screens/help_screen.dart';
import '../screens/history_screen.dart';
import '../screens/integrated_advisory_screen.dart';
import '../screens/language_screen.dart';
import '../screens/leaf_disease_screen.dart';
import '../screens/login_screen.dart';
import '../screens/main_navigation_shell.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/soil_form_screen.dart';

class AgriAppDrawer extends StatelessWidget {
  const AgriAppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final shell = MainNavigationShell.maybeOf(context);

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryDarkGreen, AppTheme.primaryGreen],
              ),
            ),
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.eco_rounded, size: 40, color: Colors.white),
                  const SizedBox(height: 8),
                  Text(
                    l10n.appTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.appTagline,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard, color: AppTheme.primaryGreen),
            title: Text(l10n.navHome),
            onTap: () {
              Navigator.of(context).pop();
              if (shell != null) {
                shell.switchTab(0);
              }
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.center_focus_strong,
              color: AppTheme.primaryGreen,
            ),
            title: Text(l10n.diseaseVisionTitle),
            onTap: () {
              Navigator.of(context).pop();
              if (shell != null) {
                shell.switchTab(1);
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LeafDiseaseScreen()),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.terrain, color: AppTheme.primaryGreen),
            title: Text(l10n.soilScreenTitle),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SoilFormScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.chat_bubble_outline_rounded,
              color: AppTheme.primaryGreen,
            ),
            title: Text(l10n.chatTitle),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const ChatScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.hub, color: AppTheme.primaryGreen),
            title: Text(l10n.integratedScreenTitle),
            onTap: () {
              Navigator.of(context).pop();
              if (shell != null) {
                shell.switchTab(2);
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const IntegratedAdvisoryScreen(),
                  ),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.history, color: AppTheme.primaryGreen),
            title: Text(l10n.historyScreenTitle),
            onTap: () {
              Navigator.of(context).pop();
              if (shell != null) {
                shell.switchTab(3);
              } else {
                final provider = Provider.of<AppProvider>(context, listen: false);
                provider.markHistoryAsViewed();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.library_books,
              color: AppTheme.primaryGreen,
            ),
            title: Text(l10n.cropLibraryTitle),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CropLibraryScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.person, color: AppTheme.secondaryGreen),
            title: Text(l10n.navProfile),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.translate,
              color: AppTheme.secondaryGreen,
            ),
            title: Text(l10n.settingsLanguage),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LanguageScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings, color: AppTheme.secondaryGreen),
            title: Text(l10n.navSettings),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.help_outline,
              color: AppTheme.secondaryGreen,
            ),
            title: Text(l10n.navHelp),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HelpScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.alertRed),
            title: Text(l10n.authLogout),
            onTap: () async {
              final confirmed = await AgriConfirmDialog.show(
                context,
                title: l10n.authLogout,
                message: 'Are you sure you want to log out of AgriAI?',
                confirmLabel: l10n.authLogout,
                cancelLabel: l10n.commonCancel,
                icon: Icons.logout_rounded,
                isDestructive: true,
              );
              if (!confirmed || !context.mounted) return;
              Navigator.of(context).pop();
              final provider = Provider.of<AppProvider>(context, listen: false);
              await provider.logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
