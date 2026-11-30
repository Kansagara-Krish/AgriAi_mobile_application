import 'package:flutter/material.dart';

import '../constants/theme.dart';
import '../models/diagnostic_models.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';

class FertilizerDetailsScreen extends StatelessWidget {
  final FertilizerPrescriptionItem? fertilizerItem;
  final PlantProtectionItem? protectionItem;
  final String crop;

  const FertilizerDetailsScreen({
    super.key,
    this.fertilizerItem,
    this.protectionItem,
    required this.crop,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title =
        fertilizerItem?.recommendedChemical ??
        protectionItem?.recommendedProtection ??
        l10n.prescriptionDefaultTitle;
    final dosage =
        fertilizerItem?.dosage ??
        protectionItem?.dosage ??
        l10n.prescriptionDefaultDosage;
    final type = fertilizerItem != null
        ? localizedPrescriptionCategory(fertilizerItem!.prescriptionType, l10n)
        : protectionItem != null
        ? localizedUrgency(protectionItem!.urgency, l10n)
        : l10n.prescriptionDefaultAction;
    final advisory =
        fertilizerItem?.advisory ??
        protectionItem?.farmerAdvisory ??
        l10n.prescriptionDefaultAdvisory;
    final reason =
        fertilizerItem?.reason ??
        l10n.historyLeafDiagnosis(
          localizedDiagnosis(protectionItem?.targetCondition ?? '', l10n),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.prescriptionTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: AppTheme.accentLight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: AppTheme.primaryGreen,
                          child: Icon(Icons.medication, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: AppTheme.primaryDarkGreen,
                                ),
                              ),
                              Text(
                                l10n.prescriptionCropCategory(
                                  localizedCrop(crop, l10n),
                                  type,
                                ),
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _infoCard(
              title: l10n.prescriptionDosageTitle,
              icon: Icons.scale,
              color: Colors.teal,
              content: dosage,
            ),
            const SizedBox(height: 12),
            _infoCard(
              title: l10n.prescriptionAdvisoryTitle,
              icon: Icons.agriculture,
              color: AppTheme.secondaryGreen,
              content: advisory,
            ),
            const SizedBox(height: 12),
            _infoCard(
              title: l10n.prescriptionRationaleTitle,
              icon: Icons.info_outline,
              color: Colors.blueGrey,
              content: reason,
            ),
            const SizedBox(height: 16),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFFFCC80)),
              ),
              color: const Color(0xFFFFF8E1),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.shield, color: AppTheme.accentSalinity),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.prescriptionPrecaution,
                        style: TextStyle(fontSize: 13, color: Colors.black87),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required String title,
    required IconData icon,
    required Color color,
    required String content,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(content, style: const TextStyle(fontSize: 14, height: 1.4)),
          ],
        ),
      ),
    );
  }
}
