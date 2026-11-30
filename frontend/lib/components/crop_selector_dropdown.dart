import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../constants/theme.dart';

class CropSelectorDropdown extends StatelessWidget {
  final String selectedCrop;
  final ValueChanged<String?> onChanged;
  final bool includeAllOption;

  static const List<String> crops = [
    'Guava',
    'Papaya',
    'Brinjal',
    'Castor',
    'Cumin',
  ];

  const CropSelectorDropdown({
    super.key,
    required this.selectedCrop,
    required this.onChanged,
    this.includeAllOption = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final list = includeAllOption ? ['All', ...crops] : crops;
    final cropLabels = {
      'All': l10n.historyAllCrops,
      'Guava': l10n.cropGuava.split(' (').first,
      'Papaya': l10n.cropPapaya.split(' (').first,
      'Brinjal': l10n.cropBrinjal.split(' (').first,
      'Castor': l10n.cropCastor.split(' (').first,
      'Cumin': l10n.cropCumin.split(' (').first,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC8E6C9), width: 1.5),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: list.contains(selectedCrop) ? selectedCrop : list.first,
          isExpanded: true,
          icon: const Icon(Icons.eco, color: AppTheme.primaryGreen),
          items: list.map((crop) {
            return DropdownMenuItem<String>(
              value: crop,
              child: Row(
                children: [
                  const Icon(Icons.circle, size: 8, color: AppTheme.accentLeaf),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      cropLabels[crop] ?? crop,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
