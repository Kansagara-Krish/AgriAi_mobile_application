import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/agri_header_back_button.dart';
import '../providers/app_provider.dart';
import '../constants/theme.dart';
import '../models/diagnostic_models.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import '../components/animated_page_content.dart';

class CropLibraryScreen extends StatefulWidget {
  const CropLibraryScreen({super.key});

  @override
  State<CropLibraryScreen> createState() => _CropLibraryScreenState();
}

class _CropLibraryScreenState extends State<CropLibraryScreen> {
  List<CropModel> _crops = [];
  bool _isLoading = true;

  String _localizedDescription(String crop, AppLocalizations l10n) =>
      switch (crop.trim().toLowerCase()) {
        'guava' => l10n.cropDescriptionGuava,
        'papaya' => l10n.cropDescriptionPapaya,
        'brinjal' || 'eggplant' => l10n.cropDescriptionBrinjal,
        'castor' => l10n.cropDescriptionCastor,
        'cumin' => l10n.cropDescriptionCumin,
        _ => '',
      };

  @override
  void initState() {
    super.initState();
    _loadCrops();
  }

  void _loadCrops() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final list = await provider.apiService.getCrops();
    if (mounted) {
      setState(() {
        _crops = list;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        title: Text(l10n.cropLibraryTitle),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _crops.length,
              itemBuilder: (context, idx) {
                final crop = _crops[idx];
                return AnimatedPageContent(
                  delay: Duration(milliseconds: idx.clamp(0, 5).toInt() * 75),
                  child: Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ExpansionTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.surfaceTint(context),
                        child: Icon(
                          Icons.eco,
                          color: AppTheme.accentOnSurface(context),
                        ),
                      ),
                      title: Text(
                        localizedCrop(crop.name, l10n),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      subtitle: Text(
                        crop.scientificName,
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 13,
                          color: AppTheme.textSecondary(context),
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _localizedDescription(crop.name, l10n).isEmpty
                                    ? crop.description
                                    : _localizedDescription(crop.name, l10n),
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  _infoBadge(
                                    l10n.cropOptimalPh,
                                    crop.optimalPhRange,
                                    Colors.teal,
                                  ),
                                  const SizedBox(width: 8),
                                  _infoBadge(
                                    l10n.cropOptimalEc,
                                    crop.optimalEcRange,
                                    Colors.indigo,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                l10n.cropRecognizedConditions,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: AppTheme.accentOnSurface(context),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: crop.diseases.map((d) {
                                  final isHealthy = d.toLowerCase().contains(
                                    'healthy',
                                  );
                                  final isDark = AppTheme.isDark(context);
                                  return Chip(
                                    backgroundColor: isHealthy
                                        ? AppTheme.surfaceTint(context)
                                        : (isDark
                                              ? const Color(0xFF3A1E1E)
                                              : const Color(0xFFFFEBEE)),
                                    label: Text(
                                      l10n.localeName.startsWith('en')
                                          ? (crop.diseaseDisplayNames[d] ??
                                                localizedDiagnosis(d, l10n))
                                          : localizedDiagnosis(d, l10n),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isHealthy
                                            ? AppTheme.accentOnSurface(context)
                                            : AppTheme.alertRed,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _infoBadge(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
