import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/agri_header_back_button.dart';
import '../providers/app_provider.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../components/animated_page_content.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final l10n = AppLocalizations.of(context)!;
    final currentLang = provider.currentLocale.languageCode;

    return Scaffold(
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        title: Text(l10n.languageChooseTitle),
      ),
      body: AnimatedPageContent(
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            Text(
              l10n.languagePreferred,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryDarkGreen,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.languageDescription,
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 24),
            _buildLangCard(
              context: context,
              title: l10n.langEnglish,
              subtitle: l10n.languageEnglishSubtitle,
              code: 'en',
              isSelected: currentLang == 'en',
              onTap: () => provider.setLocale('en'),
            ),
            const SizedBox(height: 12),
            _buildLangCard(
              context: context,
              title: l10n.langHindi,
              subtitle: l10n.languageHindiSubtitle,
              code: 'hi',
              isSelected: currentLang == 'hi',
              onTap: () => provider.setLocale('hi'),
            ),
            const SizedBox(height: 12),
            _buildLangCard(
              context: context,
              title: l10n.langGujarati,
              subtitle: l10n.languageGujaratiSubtitle,
              code: 'gu',
              isSelected: currentLang == 'gu',
              onTap: () => provider.setLocale('gu'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.languageConfirm),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLangCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String code,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: isSelected ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
          width: 2,
        ),
      ),
      color: isSelected ? AppTheme.accentLight : Colors.white,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: isSelected
              ? AppTheme.primaryGreen
              : Colors.grey[200],
          child: Text(
            code.toUpperCase(),
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
        trailing: isSelected
            ? const Icon(
                Icons.check_circle_rounded,
                color: AppTheme.primaryGreen,
                size: 26,
              )
            : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
      ),
    );
  }
}
