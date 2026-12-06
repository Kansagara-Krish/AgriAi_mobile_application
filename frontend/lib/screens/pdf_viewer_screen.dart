import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import '../services/pdf_saver.dart';

class PdfViewerScreen extends StatefulWidget {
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
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  bool _isDownloading = false;
  String? _savedPath;

  Future<void> _downloadReport(
    String fullUrl,
    String? authToken,
    AppLocalizations l10n,
  ) async {
    if (fullUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pdfBackendAvailable)),
      );
      return;
    }
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pdfOpening(fullUrl)),
          backgroundColor: AppTheme.primaryGreen,
        ),
      );
      return;
    }

    setState(() => _isDownloading = true);
    try {
      final headers = <String, String>{};
      if (authToken != null && authToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $authToken';
      }
      final response = await http
          .get(Uri.parse(fullUrl), headers: headers)
          .timeout(const Duration(seconds: 30));

      if (!mounted) return;
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final path = await saveAndOpenPdf(
        bytes: response.bodyBytes,
        fileName: 'AgriAI_Report_${widget.sampleId}.pdf',
      );
      if (!mounted) return;
      setState(() => _savedPath = path);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PDF saved: $path'),
          backgroundColor: AppTheme.primaryGreen,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to download PDF: $e'),
          backgroundColor: AppTheme.alertRed,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<AppProvider>(context);
    final fullUrl = provider.apiService.getAbsoluteAssetUrl(widget.reportUrl);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pdfReportTitle(widget.sampleId)),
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
                      l10n.pdfReportTitle(widget.sampleId),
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
                        localizedCrop(widget.crop, l10n),
                        localizedRisk(widget.overallRisk, l10n),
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
                      widget.agronomicSummary ?? l10n.pdfFallbackSummary,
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
                    if (_savedPath != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Saved to: $_savedPath',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.primaryDarkGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _isDownloading
                  ? null
                  : () => _downloadReport(
                      fullUrl,
                      provider.apiService.authToken,
                      l10n,
                    ),
              icon: _isDownloading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.file_download),
              label: Text(l10n.pdfDownloadOpen),
            ),
          ],
        ),
      ),
    );
  }
}
