import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/agri_header_back_button.dart';
import '../components/animated_page_content.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import '../models/diagnostic_models.dart';
import '../providers/app_provider.dart';
import 'pdf_viewer_screen.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  late Future<List<DiagnosisRecordModel>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  void _loadReports() {
    _reportsFuture = context.read<AppProvider>().apiService.getMyReports();
  }

  void _openReport(DiagnosisRecordModel record) {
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
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        title: Text(l10n.profileReportsTitle),
        actions: [
          IconButton(
            tooltip: l10n.historyRefreshRecords,
            onPressed: () => setState(_loadReports),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: !provider.isAuthenticated
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.profileReportsLoginRequired,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : FutureBuilder<List<DiagnosisRecordModel>>(
              future: _reportsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.profileReportsError,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => setState(_loadReports),
                            icon: const Icon(Icons.refresh),
                            label: Text(l10n.historyRefreshRecords),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final reports = snapshot.data ?? const [];
                if (reports.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 56,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.profileReportsEmpty,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return AnimatedPageContent(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: reports.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final record = reports[index];
                      final date = record.timestamp.contains('T')
                          ? record.timestamp.split('T').first
                          : record.timestamp;
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.surfaceTint(context),
                            child: Icon(
                              Icons.description_outlined,
                              color: AppTheme.accentOnSurface(context),
                            ),
                          ),
                          title: Text(
                            record.customName?.trim().isNotEmpty == true
                                ? record.customName!.trim()
                                : record.sampleId,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${localizedCrop(record.crop, l10n)} · $date',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _openReport(record),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
