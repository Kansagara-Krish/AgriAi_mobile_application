import 'package:flutter/material.dart';

import '../components/agri_header_back_button.dart';
import '../components/animated_page_content.dart';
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
    final title = localizedAgronomyText(
      fertilizerItem?.recommendedChemical ??
          protectionItem?.recommendedProtection ??
          l10n.prescriptionDefaultTitle,
      l10n,
    );
    final dosage = localizedAgronomyText(
      fertilizerItem?.dosage ??
          protectionItem?.dosage ??
          l10n.prescriptionDefaultDosage,
      l10n,
    );
    final type = fertilizerItem != null
        ? localizedPrescriptionCategory(fertilizerItem!.prescriptionType, l10n)
        : protectionItem != null
        ? localizedUrgency(protectionItem!.urgency, l10n)
        : l10n.prescriptionDefaultAction;
    final advisory = localizedAgronomyText(
      fertilizerItem?.advisory ??
          protectionItem?.farmerAdvisory ??
          l10n.prescriptionDefaultAdvisory,
      l10n,
    );
    final reason = localizedAgronomyText(
      fertilizerItem?.reason ??
          l10n.historyLeafDiagnosis(
            localizedDiagnosis(protectionItem?.targetCondition ?? '', l10n),
          ),
      l10n,
    );

    final isDark = AppTheme.isDark(context);

    return Scaffold(
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        title: Text(l10n.prescriptionTitle),
      ),
      body: AnimatedPageContent(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: AppTheme.surfaceTint(context),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: fertilizerItem != null
                                ? AppTheme.primaryGreen
                                : AppTheme.alertRed,
                            child: Icon(
                              fertilizerItem != null
                                  ? Icons.eco_rounded
                                  : Icons.shield_outlined,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: AppTheme.accentOnSurface(context),
                                  ),
                                ),
                                Text(
                                  l10n.prescriptionCropCategory(
                                    localizedCrop(crop, l10n),
                                    type,
                                  ),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary(context),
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
              const SizedBox(height: 20),
              _infoSection(
                context: context,
                title: l10n.prescriptionDosageTitle,
                icon: Icons.scale,
                color: Colors.teal,
                content: dosage,
              ),
              const Divider(height: 28),
              _infoSection(
                context: context,
                title: l10n.prescriptionAdvisoryTitle,
                icon: Icons.agriculture,
                color: AppTheme.secondaryGreen,
                content: advisory,
              ),
              const Divider(height: 28),
              _infoSection(
                context: context,
                title: l10n.prescriptionRationaleTitle,
                icon: Icons.info_outline,
                color: AppTheme.textSecondary(context),
                content: reason,
              ),
              const Divider(height: 28),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF2D2212)
                      : const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(12),
                  border: const Border(
                    left: BorderSide(color: AppTheme.accentSalinity, width: 4),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.shield, color: AppTheme.accentSalinity),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.prescriptionPrecaution,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textPrimary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoSection({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required String content,
  }) {
    return Column(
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
        Text(
          content,
          style: TextStyle(
            fontSize: 14,
            height: 1.45,
            color: AppTheme.textPrimary(context),
          ),
        ),
      ],
    );
  }
}
