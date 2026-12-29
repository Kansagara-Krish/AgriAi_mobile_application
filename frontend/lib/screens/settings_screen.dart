import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/agri_header_back_button.dart';
import '../providers/app_provider.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../components/connection_status_badge.dart';
import '../components/animated_page_content.dart';
import 'language_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _urlController;
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<AppProvider>(context, listen: false);
    _urlController = TextEditingController(text: provider.baseUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    setState(() => _isTesting = true);
    final provider = Provider.of<AppProvider>(context, listen: false);
    try {
      final isOnline = await provider.setBaseUrl(_urlController.text.trim());
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      final canAuthenticate = provider.apiService.isCredentialTransportSecure;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            !isOnline
                ? l10n.settingsTestFailed(_urlController.text.trim())
                : canAuthenticate
                ? l10n.settingsTestSuccess
                : l10n.settingsTestInsecure,
          ),
          backgroundColor: isOnline && canAuthenticate
              ? AppTheme.primaryGreen
              : AppTheme.alertRed,
        ),
      );
    } on FormatException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.settingsInvalidUrl),
          backgroundColor: AppTheme.alertRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _isTesting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        title: Text(l10n.settingsScreenTitle),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Center(child: ConnectionStatusBadge(showLabel: false)),
          ),
        ],
      ),
      body: AnimatedPageContent(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.dns, color: AppTheme.primaryGreen),
                        SizedBox(width: 8),
                        Text(
                          l10n.settingsBackendConfig,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _urlController,
                      decoration: InputDecoration(
                        labelText: l10n.settingsApiUrl,
                        hintText: l10n.settingsApiHint,
                        prefixIcon: const Icon(Icons.link),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.settingsSecurityNotice,
                      style: TextStyle(color: AppTheme.alertRed, fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.settingsQuickPresets,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        ActionChip(
                          label: const Text(
                            'Android (10.0.2.2)',
                            style: TextStyle(fontSize: 11),
                          ),
                          onPressed: () {
                            setState(() {
                              _urlController.text = 'http://10.0.2.2:8000/api';
                            });
                          },
                        ),
                        ActionChip(
                          label: const Text(
                            'Localhost (8000)',
                            style: TextStyle(fontSize: 11),
                          ),
                          onPressed: () {
                            setState(() {
                              _urlController.text = 'http://localhost:8000/api';
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isTesting ? null : _testConnection,
                        icon: _isTesting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.wifi_tethering),
                        label: Text(
                          _isTesting
                              ? l10n.settingsTestingLink
                              : l10n.settingsSaveTest,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.translate,
                      color: AppTheme.secondaryGreen,
                    ),
                    title: Text(
                      l10n.settingsLanguage,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      provider.currentLocale.languageCode == 'gu'
                          ? 'ગુજરાતી'
                          : provider.currentLocale.languageCode == 'hi'
                          ? 'हिन्दी'
                          : 'English',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const LanguageScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(
                      Icons.dark_mode,
                      color: AppTheme.secondaryGreen,
                    ),
                    title: Text(
                      l10n.settingsTheme,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(l10n.settingsDarkModeHint),
                    value: provider.isDarkMode,
                    onChanged: (val) => provider.toggleTheme(val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.info_outline,
                  color: AppTheme.primaryDarkGreen,
                ),
                title: Text(
                  l10n.settingsVersion,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(l10n.settingsVersionDescription),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
