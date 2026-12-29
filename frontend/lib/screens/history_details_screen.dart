import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/agri_header_back_button.dart';
import '../components/animated_page_content.dart';
import '../components/whatsapp_report_button.dart';
import '../components/gradcam_viewer.dart';
import '../constants/theme.dart';
import '../models/diagnostic_models.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import '../providers/app_provider.dart';
import 'pdf_viewer_screen.dart';
import 'chat_screen.dart';

String _recordAssetUrl(AppProvider provider, String? filename) {
  if (filename == null || filename.isEmpty) return '';
  final path = filename.startsWith('/') || filename.startsWith('http')
      ? filename
      : '/uploads/$filename';
  return provider.apiService.getAbsoluteAssetUrl(path);
}

class HistoryDetailsScreen extends StatelessWidget {
  final DiagnosisRecordModel record;

  const HistoryDetailsScreen({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<AppProvider>();
    final originalImageUrl = _recordAssetUrl(provider, record.imageFilename);
    final gradcamUrl = _recordAssetUrl(provider, record.gradcamFilename);
    final hasDiagnosticImages =
        originalImageUrl.isNotEmpty || gradcamUrl.isNotEmpty;
    Color riskColor = AppTheme.accentLeaf;
    if (record.overallRiskLevel?.toLowerCase() == 'moderate') {
      riskColor = Colors.orange;
    }
    if (record.overallRiskLevel?.toLowerCase() == 'high') {
      riskColor = AppTheme.alertRed;
    }
    if (record.overallRiskLevel?.toLowerCase() == 'severe') {
      riskColor = Colors.purple;
    }

    return Scaffold(
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        title: Text(
          record.customName?.trim().isNotEmpty == true
              ? record.customName!.trim()
              : localizedCrop(record.crop, l10n),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: l10n.historyViewPdf,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PdfViewerScreen(
                    sampleId: record.sampleId,
                    reportUrl: '/api/reports/${record.id}',
                    crop: record.crop,
                    overallRisk: record.overallRiskLevel ?? 'N/A',
                    agronomicSummary: record.agronomicSummary,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: AnimatedPageContent(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Metadata Card (Strong Result Card)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            localizedCrop(record.crop, l10n),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: AppTheme.accentOnSurface(context),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: riskColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: riskColor),
                            ),
                            child: Text(
                              l10n.resultRiskLabel(
                                localizedRisk(
                                  record.overallRiskLevel ?? "Normal",
                                  l10n,
                                ),
                              ),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: riskColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          l10n.historyDateLabel(
                            record.timestamp.split("T").first,
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              if (hasDiagnosticImages) ...[
                GradCamViewer(
                  gradcamUrl: gradcamUrl.isNotEmpty ? gradcamUrl : null,
                  originalImageUrl: originalImageUrl.isNotEmpty
                      ? originalImageUrl
                      : null,
                ),
                const SizedBox(height: 16),
              ],

              // Leaf Condition
              if (record.leafDisease != null) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.surfaceTint(context),
                    child: Icon(
                      Icons.eco_outlined,
                      color: AppTheme.accentOnSurface(context),
                    ),
                  ),
                  title: Text(
                    l10n.historyLeafDiagnosis(
                      localizedDiagnosis(record.leafDisease!, l10n),
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Text(
                    l10n.historyConfidenceLabel(
                      record.leafConfidence?.toStringAsFixed(1) ?? "N/A",
                    ),
                  ),
                ),
                const Divider(height: 20),
              ],

              // Soil Health
              if (record.soilStatus != null) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.surfaceTint(context),
                    child: const Icon(
                      Icons.terrain_outlined,
                      color: AppTheme.secondaryGreen,
                    ),
                  ),
                  title: Text(
                    l10n.historySoilHealth(
                      localizedSoilStatus(record.soilStatus!, l10n),
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Text(
                    l10n.historyConfidenceLabel(
                      record.soilConfidence?.toStringAsFixed(1) ?? "N/A",
                    ),
                  ),
                ),
                const Divider(height: 20),
              ],

              // Agronomic Summary
              if (record.agronomicSummary != null) ...[
                Text(
                  l10n.historyAgronomicSynthesis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.accentOnSurface(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  record.agronomicSummary!,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
                const Divider(height: 28),
              ],

              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PdfViewerScreen(
                        sampleId: record.sampleId,
                        reportUrl: '/api/reports/${record.id}',
                        crop: record.crop,
                        overallRisk: record.overallRiskLevel ?? 'N/A',
                        agronomicSummary: record.agronomicSummary,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.picture_as_pdf),
                label: Text(l10n.historyViewOfficialPdf),
              ),
              const SizedBox(height: 12),
              WhatsAppReportButton(
                sampleId: record.sampleId,
                crop: localizedCrop(record.crop, l10n),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        initialDiagnosisId: record.sampleId,
                        initialDiagnosisLabel:
                            '${record.crop} · ${record.sampleId}',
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
