import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/theme.dart';
import '../models/diagnostic_models.dart';
import '../providers/app_provider.dart';
import '../components/animated_page_content.dart';
import '../components/email_report_button.dart';
import '../services/tts_service.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import 'fertilizer_details_screen.dart';
import 'pdf_viewer_screen.dart';
import 'chat_screen.dart';

class SoilResultScreen extends StatefulWidget {
  final SoilPredictionResult result;

  const SoilResultScreen({super.key, required this.result});

  @override
  State<SoilResultScreen> createState() => _SoilResultScreenState();
}

class _SoilResultScreenState extends State<SoilResultScreen> {
  bool _isSpeaking = false;

  @override
  void dispose() {
    TtsService.stop();
    super.dispose();
  }

  _FarmerSoilInsight _buildFarmerInsight(ShapImpact sf) {
    final f = sf.feature;
    final val = sf.measuredValue;
    if (f == 'Conductivity') {
      final dsm = val / 1000.0;
      if (dsm > 2.0) {
        return _FarmerSoilInsight(
          title: 'Salt Level (EC): ${dsm.toStringAsFixed(2)} dS/m',
          badge: 'High ⚠',
          color: AppTheme.alertRed,
          advice: 'High salt blocks nutrient uptake — flush with clean water or apply gypsum.',
        );
      } else if (dsm < 0.3) {
        return _FarmerSoilInsight(
          title: 'Salt Level (EC): ${dsm.toStringAsFixed(2)} dS/m',
          badge: 'Low ⬇',
          color: AppTheme.accentSalinity,
          advice: 'Very low dissolved salts — apply balanced organic compost or NPK.',
        );
      }
      return _FarmerSoilInsight(
        title: 'Salt Level (EC): ${dsm.toStringAsFixed(2)} dS/m',
        badge: 'Optimal ✓',
        color: AppTheme.accentLeaf,
        advice: 'Salt level is safe for healthy root growth.',
      );
    }
    if (f == 'pH') {
      if (val < 6.0) {
        return _FarmerSoilInsight(
          title: 'Soil pH: ${val.toStringAsFixed(1)}',
          badge: 'Acidic (Low) ⬇',
          color: AppTheme.accentSalinity,
          advice: 'Soil is acidic — apply agricultural lime to balance pH.',
        );
      } else if (val > 7.8) {
        return _FarmerSoilInsight(
          title: 'Soil pH: ${val.toStringAsFixed(1)}',
          badge: 'Alkaline (High) ⚠',
          color: AppTheme.alertRed,
          advice: 'Soil is alkaline — apply gypsum or organic manure.',
        );
      }
      return _FarmerSoilInsight(
        title: 'Soil pH: ${val.toStringAsFixed(1)}',
        badge: 'Optimal ✓',
        color: AppTheme.accentLeaf,
        advice: 'pH is in the ideal range for nutrient absorption.',
      );
    }
    if (f == 'Nitrogen') {
      if (val < 250) {
        return _FarmerSoilInsight(
          title: 'Nitrogen (N): ${val.toStringAsFixed(0)} kg/ha',
          badge: 'Low ⬇',
          color: AppTheme.alertRed,
          advice: 'Low nitrogen — apply urea or nitrogen-rich organic compost.',
        );
      } else if (val > 560) {
        return _FarmerSoilInsight(
          title: 'Nitrogen (N): ${val.toStringAsFixed(0)} kg/ha',
          badge: 'High ⚠',
          color: AppTheme.accentSalinity,
          advice: 'Excess nitrogen — reduce urea to avoid leafy overgrowth.',
        );
      }
      return _FarmerSoilInsight(
        title: 'Nitrogen (N): ${val.toStringAsFixed(0)} kg/ha',
        badge: 'Optimal ✓',
        color: AppTheme.accentLeaf,
        advice: 'Nitrogen level supports healthy vegetative growth.',
      );
    }
    if (f == 'Phosphorus') {
      if (val < 20) {
        return _FarmerSoilInsight(
          title: 'Phosphorus (P): ${val.toStringAsFixed(0)} kg/ha',
          badge: 'Low ⬇',
          color: AppTheme.alertRed,
          advice: 'Low phosphorus — apply DAP or SSP near the root zone.',
        );
      }
      return _FarmerSoilInsight(
        title: 'Phosphorus (P): ${val.toStringAsFixed(0)} kg/ha',
        badge: 'Optimal ✓',
        color: AppTheme.accentLeaf,
        advice: 'Phosphorus is sufficient for strong root development.',
      );
    }
    if (f == 'Potassium') {
      if (val < 140) {
        return _FarmerSoilInsight(
          title: 'Potassium (K): ${val.toStringAsFixed(0)} kg/ha',
          badge: 'Low ⬇',
          color: AppTheme.alertRed,
          advice: 'Low potassium — apply MOP/SOP to improve fruit quality and disease resistance.',
        );
      }
      return _FarmerSoilInsight(
        title: 'Potassium (K): ${val.toStringAsFixed(0)} kg/ha',
        badge: 'Optimal ✓',
        color: AppTheme.accentLeaf,
        advice: 'Potassium supports water balance and crop resilience.',
      );
    }
    if (f == 'Sulphur') {
      if (val < 10) {
        return _FarmerSoilInsight(
          title: 'Sulphur (S): ${val.toStringAsFixed(1)} ppm',
          badge: 'Low ⬇',
          color: AppTheme.accentSalinity,
          advice: 'Low sulphur — apply elemental sulphur or gypsum.',
        );
      }
      return _FarmerSoilInsight(
        title: 'Sulphur (S): ${val.toStringAsFixed(1)} ppm',
        badge: 'Optimal ✓',
        color: AppTheme.accentLeaf,
        advice: 'Sulphur level is adequate for protein and oil synthesis.',
      );
    }
    if (f == 'Zinc') {
      if (val < 0.6) {
        return _FarmerSoilInsight(
          title: 'Zinc (Zn): ${val.toStringAsFixed(2)} ppm',
          badge: 'Low ⬇',
          color: AppTheme.alertRed,
          advice: 'Zinc deficiency — apply zinc sulphate (ZnSO4) soil or foliar spray.',
        );
      }
      return _FarmerSoilInsight(
        title: 'Zinc (Zn): ${val.toStringAsFixed(2)} ppm',
        badge: 'Optimal ✓',
        color: AppTheme.accentLeaf,
        advice: 'Zinc is in the healthy range.',
      );
    }
    if (f == 'Ferrous') {
      if (val < 4.5) {
        return _FarmerSoilInsight(
          title: 'Iron (Fe): ${val.toStringAsFixed(1)} ppm',
          badge: 'Low ⬇',
          color: AppTheme.alertRed,
          advice: 'Iron deficiency — apply ferrous sulphate (FeSO4) with organic matter.',
        );
      }
      return _FarmerSoilInsight(
        title: 'Iron (Fe): ${val.toStringAsFixed(1)} ppm',
        badge: 'Optimal ✓',
        color: AppTheme.accentLeaf,
        advice: 'Iron level is sufficient for chlorophyll production.',
      );
    }
    return _FarmerSoilInsight(
      title: '$f: ${val.toStringAsFixed(2)}',
      badge: sf.shapValue >= 0 ? 'Optimal ✓' : 'Check ⚠',
      color: sf.shapValue >= 0 ? AppTheme.accentLeaf : AppTheme.accentSalinity,
      advice: sf.shapValue >= 0
          ? 'Within acceptable range.'
          : 'Consider soil amendment for this parameter.',
    );
  }

  String _buildSpeechSummary(SoilPredictionResult result, List<_FarmerSoilInsight> insights) {
    final buffer = StringBuffer();
    buffer.write('Soil report for ${result.crop}. ');
    buffer.write('Overall status is ${result.status}, with ${(result.pHealthy * 100).toStringAsFixed(0)} percent health score. ');
    for (final item in insights.take(4)) {
      buffer.write('${item.title}, ${item.badge.replaceAll(RegExp(r'[✓⚠⬇]'), '')}. ${item.advice} ');
    }
    return buffer.toString();
  }

  Future<void> _toggleSpeak(String text, String langCode) async {
    if (_isSpeaking) {
      await TtsService.stop();
      if (mounted) setState(() => _isSpeaking = false);
      return;
    }
    if (mounted) setState(() => _isSpeaking = true);
    await TtsService.speak(text, languageCode: langCode);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<AppProvider>(context);
    final result = widget.result;
    final isHealthy = result.status.toLowerCase() == 'healthy';
    final statusColor = isHealthy ? AppTheme.accentLeaf : AppTheme.alertRed;
    final insights = result.topShapFeatures.map(_buildFarmerInsight).toList();
    final speechText = _buildSpeechSummary(result, insights);

    final isDark = AppTheme.isDark(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.soilResultTitle)),
      body: AnimatedPageContent(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: isHealthy
                    ? AppTheme.surfaceTint(context)
                    : (isDark
                          ? const Color(0xFF331B1B)
                          : const Color(0xFFFFEBEE)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: statusColor, width: 1.5),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Icon(
                        isHealthy ? Icons.eco_rounded : Icons.warning_rounded,
                        size: 54,
                        color: statusColor,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.soilStatusLabel(
                          localizedSoilStatus(result.status, l10n),
                        ),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.soilCropHealthyProbability(
                          localizedCrop(result.crop, l10n),
                          (result.pHealthy * 100).toStringAsFixed(1),
                        ),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppTheme.textPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonalIcon(
                        onPressed: () => _toggleSpeak(
                          speechText,
                          provider.currentLocale.languageCode,
                        ),
                        icon: Icon(
                          _isSpeaking
                              ? Icons.stop_circle_outlined
                              : Icons.volume_up_rounded,
                        ),
                        label: Text(
                          _isSpeaking
                              ? l10n.resultStopAudio
                              : l10n.resultListenReport,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(
                    Icons.agriculture_rounded,
                    color: AppTheme.accentOnSurface(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.soilWhatReportMeans,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppTheme.accentOnSurface(context),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (insights.isEmpty)
                Text(
                  l10n.soilNoShapFeatures,
                  style: const TextStyle(fontStyle: FontStyle.italic),
                )
              else
                ...insights.map((item) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: item.color.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppTheme.textPrimary(context),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: item.color,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                item.badge,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.advice,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              const Divider(height: 28),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.science_outlined,
                  color: AppTheme.accentOnSurface(context),
                ),
                title: Text(
                  l10n.soilTechnicalDetails,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
                subtitle: Text(
                  l10n.soilShapExplanation,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary(context),
                  ),
                ),
                childrenPadding: const EdgeInsets.only(top: 8, bottom: 12),
                children: [
                  if (result.topShapFeatures.isEmpty)
                    Text(
                      l10n.soilNoShapFeatures,
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    )
                  else
                    ...result.topShapFeatures.map((sf) {
                      final isPositive = sf.shapValue >= 0;
                      final barColor = isPositive
                          ? AppTheme.accentLeaf
                          : AppTheme.alertRed;
                      final normVal = (sf.shapValue.abs() / 2.0).clamp(
                        0.05,
                        1.0,
                      );
                      final displayVal = sf.feature == 'Conductivity'
                          ? '${(sf.measuredValue / 1000.0).toStringAsFixed(2)} dS/m'
                          : sf.measuredValue.toString();

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.resultFeatureValue(
                                      localizedSoilFeature(sf.feature, l10n),
                                      displayVal,
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${sf.shapValue > 0 ? "+" : ""}${sf.shapValue.toStringAsFixed(3)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: barColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: normVal,
                                      minHeight: 8,
                                      backgroundColor: AppTheme.surfaceTint(context),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        barColor,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    localizedDirection(sf.direction, l10n),
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: barColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
              const SizedBox(height: 16),
            if (!isHealthy)
              ElevatedButton.icon(
                onPressed: () {
                  final item = FertilizerPrescriptionItem(
                    prescriptionType: 'Soil Amendment',
                    recommendedChemical:
                        'Agricultural Gypsum / Organic Bio-Compost',
                    dosage: '500 kg/ha broadcast incorporation',
                    advisory:
                        'Counterbalance soil ionic imbalances before planting.',
                    reason:
                        'Sensor indices indicate sub-optimal soil condition.',
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => FertilizerDetailsScreen(
                        fertilizerItem: item,
                        crop: result.crop,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.healing_outlined),
                label: Text(l10n.soilAmendments),
              ),
            if (result.sampleId != null && result.sampleId!.isNotEmpty) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PdfViewerScreen(
                        sampleId: result.sampleId!,
                        reportUrl: '/api/reports/${result.sampleId!}',
                        crop: result.crop,
                        overallRisk: isHealthy ? 'Low' : 'High',
                        agronomicSummary:
                            'Soil health evaluation for ${result.crop}: ${result.status} (${result.confidence.toStringAsFixed(1)}% confidence).',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: Text(l10n.commonViewReport),
              ),
              const SizedBox(height: 12),
              EmailReportButton(
                sampleId: result.sampleId!,
                crop: localizedCrop(result.crop, l10n),
              ),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      initialDiagnosisId: result.sampleId,
                      initialDiagnosisLabel:
                          '${result.crop} · Soil: ${result.status}',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(l10n.chatTitle),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _FarmerSoilInsight {
  final String title;
  final String badge;
  final Color color;
  final String advice;

  const _FarmerSoilInsight({
    required this.title,
    required this.badge,
    required this.color,
    required this.advice,
  });
}
