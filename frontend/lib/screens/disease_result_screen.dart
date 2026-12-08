import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../constants/theme.dart';
import '../models/diagnostic_models.dart';
import '../services/tts_service.dart';
import '../components/animated_page_content.dart';
import '../components/email_report_button.dart';
import '../components/gradcam_viewer.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import 'fertilizer_details_screen.dart';
import 'pdf_viewer_screen.dart';
import 'chat_screen.dart';

class DiseaseResultScreen extends StatelessWidget {
  final LeafPredictionResult result;

  const DiseaseResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<AppProvider>(context);
    final isHealthy = result.predictedClass.toLowerCase().contains('healthy');
    final statusColor = isHealthy ? AppTheme.accentLeaf : AppTheme.alertRed;

    final originalFullUrl = provider.apiService.getAbsoluteAssetUrl(
      result.imageUrl,
    );
    final gradcamFullUrl = provider.apiService.getAbsoluteAssetUrl(
      result.gradcamUrl,
    );

    final isDark = AppTheme.isDark(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.diseaseResultTitleScreen)),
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
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Icon(
                        isHealthy
                            ? Icons.check_circle_outline
                            : Icons.coronavirus_outlined,
                        size: 54,
                        color: statusColor,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        localizedDiagnosis(result.predictedClass, l10n),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.diseaseCropConfidence(
                          localizedCrop(result.crop, l10n),
                          result.confidence.toStringAsFixed(1),
                        ),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppTheme.textPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          final diagnosisName = localizedDiagnosis(
                            result.predictedClass,
                            l10n,
                          );
                          final cropName = localizedCrop(result.crop, l10n);
                          final text =
                              'Leaf diagnosis for $cropName: $diagnosisName, with ${result.confidence.toStringAsFixed(0)} percent confidence.';
                          TtsService.speak(
                            text,
                            languageCode: provider.currentLocale.languageCode,
                          );
                        },
                        icon: const Icon(Icons.volume_up_rounded),
                        label: Text(l10n.resultListenDiagnosis),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GradCamViewer(
                gradcamBase64: result.gradcamBase64,
                gradcamUrl: gradcamFullUrl.isNotEmpty ? gradcamFullUrl : null,
                originalImageUrl: originalFullUrl.isNotEmpty
                    ? originalFullUrl
                    : null,
              ),
              const Divider(height: 32),
              Text(
                l10n.diseaseTopThree,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppTheme.accentOnSurface(context),
                ),
              ),
              const SizedBox(height: 12),
              ...result.top3Predictions.map((pred) {
                final pct = pred.confidence / 100.0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              localizedDiagnosis(pred.cropClass, l10n),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${pred.confidence.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: pct.clamp(0.0, 1.0),
                          minHeight: 8,
                          backgroundColor: AppTheme.surfaceTint(context),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            pred.cropClass.toLowerCase().contains('healthy')
                                ? AppTheme.accentLeaf
                                : AppTheme.secondaryGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const Divider(height: 28),
            if (!isHealthy)
              ElevatedButton.icon(
                onPressed: () {
                  final item = PlantProtectionItem(
                    targetCondition: result.predictedClass,
                    recommendedProtection:
                        'Validated Bio-Fungicide / Copper Oxychloride',
                    dosage: '2.5 gm/L water foliar spray',
                    farmerAdvisory: 'Spray immediately upon lesion observation in morning hours.',
                    urgency: 'High',
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => FertilizerDetailsScreen(
                        protectionItem: item,
                        crop: result.crop,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.medical_services_outlined),
                label: Text(l10n.diseaseProtectionRemedy),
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
                            'Leaf vision diagnosis: ${result.predictedClass} with ${result.confidence.toStringAsFixed(1)}% confidence.',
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
                          '${result.crop} · ${result.predictedClass}',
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
