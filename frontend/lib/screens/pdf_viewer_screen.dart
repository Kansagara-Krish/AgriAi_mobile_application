import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../components/agri_header_back_button.dart';
import '../components/animated_page_content.dart';
import '../components/whatsapp_report_button.dart';
import '../providers/app_provider.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import '../services/api_service.dart';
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
  bool _isSendingWhatsApp = false;
  String? _savedPath;

  Future<http.Response> _getWithoutRedirect(
    Uri uri,
    Map<String, String> headers,
  ) async {
    final request = http.Request('GET', uri)
      ..followRedirects = false
      ..headers.addAll(headers);
    final client = http.Client();
    try {
      return await http.Response.fromStream(await client.send(request));
    } finally {
      client.close();
    }
  }

  Future<void> _downloadReport(
    String fullUrl,
    String? authToken,
    AppLocalizations l10n,
  ) async {
    if (fullUrl.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.pdfBackendAvailable)));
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
        if (!ApiService.isCredentialUrl(fullUrl)) {
          throw Exception(
            AppLocalizations.of(context)!.authSecureConnectionRequired,
          );
        }
        headers['Authorization'] = 'Bearer $authToken';
      }
      final response = await _getWithoutRedirect(
        Uri.parse(fullUrl),
        headers,
      ).timeout(const Duration(seconds: 30));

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
          content: Text(l10n.reportSavedSuccess(path)),
          backgroundColor: AppTheme.primaryGreen,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.reportDownloadFailed(e.toString())),
          backgroundColor: AppTheme.alertRed,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  Future<void> _shareReport(String fullUrl, AppLocalizations l10n) async {
    final cropLabel = localizedCrop(widget.crop, l10n);
    final riskLabel = localizedRisk(widget.overallRisk, l10n);
    final summary = widget.agronomicSummary?.trim();
    final buffer = StringBuffer()
      ..writeln(l10n.reportSummaryTitle(widget.sampleId))
      ..writeln(l10n.pdfCropRisk(cropLabel, riskLabel));
    if (summary != null && summary.isNotEmpty) {
      buffer.writeln(summary);
    }
    if (fullUrl.isNotEmpty) {
      buffer.writeln(fullUrl);
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString().trim()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.reportShareSuccess),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  Future<void> _sendReportWhatsApp(
    AppProvider provider,
    AppLocalizations l10n,
  ) async {
    try {
      await confirmAndSendReportWhatsApp(
        context: context,
        sampleId: widget.sampleId,
        crop: localizedCrop(widget.crop, l10n),
        onSendingStarted: () {
          if (mounted) setState(() => _isSendingWhatsApp = true);
        },
      );
    } finally {
      if (mounted && _isSendingWhatsApp) {
        setState(() => _isSendingWhatsApp = false);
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
        leading: const AgriHeaderBackButton(),
        title: Text(l10n.reportSummaryTitle(widget.sampleId)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: l10n.pdfShareReport,
            onPressed: () => _shareReport(fullUrl, l10n),
          ),
        ],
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
                    children: [
                      const Icon(
                        Icons.description_outlined,
                        size: 56,
                        color: AppTheme.alertRed,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.reportSummaryTitle(widget.sampleId),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: AppTheme.accentOnSurface(context),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.pdfCropRisk(
                          localizedCrop(widget.crop, l10n),
                          localizedRisk(widget.overallRisk, l10n),
                        ),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.pdfSummaryTitle,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppTheme.accentOnSurface(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.agronomicSummary ?? l10n.pdfFallbackSummary,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: AppTheme.textPrimary(context),
                ),
              ),
              const Divider(height: 28),
              Text(
                l10n.pdfEndpoint,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textSecondary(context),
                ),
              ),
              const SizedBox(height: 4),
              SelectableText(
                fullUrl.isNotEmpty ? fullUrl : l10n.pdfBackendAvailable,
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.accentOnSurface(context),
                ),
              ),
              if (_savedPath != null) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.reportSavedTo(_savedPath!),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.accentOnSurface(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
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
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _shareReport(fullUrl, l10n),
                icon: const Icon(Icons.share_outlined),
                label: Text(l10n.pdfShareReport),
              ),
              if (provider.isAuthenticated) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _isSendingWhatsApp
                      ? null
                      : () => _sendReportWhatsApp(provider, l10n),
                  icon: _isSendingWhatsApp
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chat_outlined),
                  label: Text(l10n.pdfEmailReport),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
