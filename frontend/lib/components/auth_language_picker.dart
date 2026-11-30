import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';

class AuthLanguagePicker extends StatelessWidget {
  const AuthLanguagePicker({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;

    return DropdownButtonFormField<String>(
      initialValue: provider.currentLocale.languageCode,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label ?? l10n.authLanguageSelectionLabel,
        prefixIcon: const Icon(Icons.language),
      ),
      items: [
        DropdownMenuItem(
          value: 'en',
          child: Text(
            l10n.langEnglish,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        DropdownMenuItem(
          value: 'gu',
          child: Text(
            l10n.langGujarati,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        DropdownMenuItem(
          value: 'hi',
          child: Text(
            l10n.langHindi,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
      onChanged: (languageCode) {
        if (languageCode != null) {
          provider.setLocale(languageCode);
        }
      },
    );
  }
}
