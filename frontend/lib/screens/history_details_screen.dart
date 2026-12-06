import 'package:flutter/material.dart';

import '../constants/theme.dart';
import '../models/diagnostic_models.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import 'pdf_viewer_screen.dart';
import 'chat_screen.dart';

class HistoryDetailsScreen extends StatelessWidget {
  final DiagnosisRecordModel record;

  const HistoryDetailsScreen({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
        title: Text(l10n.resultRecordTitle(record.sampleId)),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Metadata Card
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
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: AppTheme.primaryDarkGreen,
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.historySampleLabel(record.sampleId),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                        Text(
                          l10n.historyDateLabel(
                            record.timestamp.split("T").first,
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Leaf Condition
            if (record.leafDisease != null) ...[
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppTheme.accentLight,
                    child: Icon(
                      Icons.center_focus_strong,
                      color: AppTheme.primaryGreen,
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
              ),
              const SizedBox(height: 12),
            ],

            // Soil Health
            if (record.soilStatus != null) ...[
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppTheme.accentLight,
                    child: Icon(Icons.terrain, color: AppTheme.secondaryGreen),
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
              ),
              const SizedBox(height: 12),
            ],

            // Agronomic Summary
            if (record.agronomicSummary != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.historyAgronomicSynthesis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        record.agronomicSummary!,
                        style: const TextStyle(fontSize: 14, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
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
    );
  }
}
