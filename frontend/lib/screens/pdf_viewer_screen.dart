import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';

class PdfViewerScreen extends StatelessWidget {
  final String sampleId;
  final String? reportUrl;
  final String crop;
  final String overallRisk;
  final String? agronomicSummary;

  const PdfViewerScreen({
    super.key,
    required this.sampleId,
    this.reportUrl,
    required this.crop,
    required this.overallRisk,
    this.agronomicSummary,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<AppProvider>(context);
    final fullUrl = provider.apiService.getAbsoluteAssetUrl(reportUrl);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pdfReportTitle(sampleId)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: l10n.pdfShareReport,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.pdfCopiedUrl(fullUrl))),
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
            Card(
              color: AppTheme.accentLight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Icon(
                      Icons.picture_as_pdf,
                      size: 64,
                      color: AppTheme.alertRed,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.pdfReportTitle(sampleId),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppTheme.primaryDarkGreen,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.pdfCropRisk(
                        localizedCrop(crop, l10n),
                        localizedRisk(overallRisk, l10n),
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.pdfSummaryTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      agronomicSummary ?? l10n.pdfFallbackSummary,
                      style: const TextStyle(fontSize: 14, height: 1.4),
                    ),
                    const Divider(height: 24),
                    Text(
                      l10n.pdfEndpoint,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      fullUrl.isNotEmpty ? fullUrl : l10n.pdfBackendAvailable,
                      style: const TextStyle(fontSize: 12, color: Colors.blue),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.pdfOpening(fullUrl)),
                    backgroundColor: AppTheme.primaryGreen,
                  ),
                );
              },
              icon: const Icon(Icons.file_download),
              label: Text(l10n.pdfDownloadOpen),
            ),
          ],
        ),
      ),
    );
  }
}
