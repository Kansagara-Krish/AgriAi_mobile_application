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
import '../screens/notes_screen.dart';
import '../screens/farmer_market_prices_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/soil_form_screen.dart';
import 'tap_feedback.dart';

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
          ListTile(
            leading: TapFeedback(
              child: Icon(
                Icons.dashboard,
                color: AppTheme.accentOnSurface(context),
              ),
            ),
            title: Text(l10n.navHome),
            onTap: () {
              Navigator.of(context).pop();
              if (shell != null) {
                shell.switchTab(0);
              }
            },
          ),
          ListTile(
            leading: TapFeedback(
              child: Icon(
                Icons.center_focus_strong,
                color: AppTheme.accentOnSurface(context),
              ),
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
            leading: TapFeedback(
              child: Icon(
                Icons.terrain,
                color: AppTheme.accentOnSurface(context),
              ),
            ),
            title: Text(l10n.soilScreenTitle),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SoilFormScreen()));
            },
          ),
          ListTile(
            leading: TapFeedback(
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                color: AppTheme.accentOnSurface(context),
              ),
            ),
            title: Text(l10n.chatTitle),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const ChatScreen()));
            },
          ),
          ListTile(
            leading: TapFeedback(
              child: Icon(
                Icons.sticky_note_2_outlined,
                color: AppTheme.accentOnSurface(context),
              ),
            ),
            title: Text(l10n.navNotes),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const NotesScreen()));
            },
          ),
          ListTile(
            leading: TapFeedback(
              child: Icon(
                Icons.storefront_outlined,
                color: AppTheme.accentOnSurface(context),
              ),
            ),
            title: Text(l10n.navMarketPrices),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const FarmerMarketPricesScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: TapFeedback(
              child: Icon(Icons.hub, color: AppTheme.accentOnSurface(context)),
            ),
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
            leading: TapFeedback(
              child: Icon(
                Icons.history,
                color: AppTheme.accentOnSurface(context),
              ),
            ),
            title: Text(l10n.historyScreenTitle),
            onTap: () {
              Navigator.of(context).pop();
              if (shell != null) {
                shell.switchTab(3);
              } else {
                final provider = Provider.of<AppProvider>(
                  context,
                  listen: false,
                );
                provider.markHistoryAsViewed();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                );
              }
            },
          ),
          ListTile(
            leading: TapFeedback(
              child: Icon(
                Icons.library_books,
                color: AppTheme.accentOnSurface(context),
              ),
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
            leading: TapFeedback(
              child: Icon(
                Icons.person,
                color: AppTheme.accentOnSurface(context),
              ),
            ),
            title: Text(l10n.navProfile),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
          ),
          ListTile(
            leading: const TapFeedback(
              child: Icon(Icons.translate, color: AppTheme.secondaryGreen),
            ),
            title: Text(l10n.settingsLanguage),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const LanguageScreen()));
            },
          ),
          ListTile(
            leading: TapFeedback(
              child: Icon(
                Icons.settings,
                color: AppTheme.accentOnSurface(context),
              ),
            ),
            title: Text(l10n.navSettings),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
          ListTile(
            leading: TapFeedback(
              child: Icon(
                Icons.help_outline,
                color: AppTheme.accentOnSurface(context),
              ),
            ),
            title: Text(l10n.navHelp),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const HelpScreen()));
            },
          ),
          ListTile(
            leading: const TapFeedback(
              child: Icon(Icons.logout, color: AppTheme.alertRed),
            ),
            title: Text(l10n.authLogout),
            onTap: () async {
              final scaffold = Scaffold.of(context);
              final navigator = Navigator.of(context, rootNavigator: true);
              final provider = Provider.of<AppProvider>(context, listen: false);
              scaffold.closeDrawer();
              await Future<void>.delayed(const Duration(milliseconds: 220));
              if (!navigator.mounted) return;

              final confirmed = await AgriConfirmDialog.show(
                navigator.context,
                title: l10n.authLogout,
                message: l10n.authLogoutConfirmMessage,
                confirmLabel: l10n.authLogout,
                cancelLabel: l10n.commonCancel,
                icon: Icons.logout_rounded,
                isDestructive: true,
                blurBackground: true,
              );
              if (!confirmed || !navigator.mounted) return;
              try {
                await provider.logout();
              } catch (_) {
                // AppProvider clears local auth state in its finally block.
                // Continue to Login even if secure-storage cleanup reports an error.
              }
              if (!navigator.mounted) return;
              navigator.pushAndRemoveUntil(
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
