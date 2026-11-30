import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../constants/theme.dart';
import '../models/diagnostic_models.dart';
import '../components/animated_page_content.dart';
import '../components/image_picker_component.dart';
import '../components/crop_selector_dropdown.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import '../components/agri_floating_bottom_bar.dart';
import '../components/agri_adaptive_header.dart';
import '../components/agri_app_drawer.dart';
import 'fertilizer_details_screen.dart';
import 'pdf_viewer_screen.dart';
import 'main_navigation_shell.dart';

class IntegratedAdvisoryScreen extends StatefulWidget {
  const IntegratedAdvisoryScreen({super.key});

  @override
  State<IntegratedAdvisoryScreen> createState() =>
      _IntegratedAdvisoryScreenState();
}

class _IntegratedAdvisoryScreenState extends State<IntegratedAdvisoryScreen>
    with AutomaticKeepAliveClientMixin {
  String _selectedCrop = 'Guava';
  bool _isPairedSample = true;
  Uint8List? _imageBytes;
  String? _filename;
  bool _isSynthesizing = false;
  IntegratedAnalysisResult? _analysisResult;

  @override
  bool get wantKeepAlive => true;

  // Typical soil sensor values
  final Map<String, double> _soilReadings = {
    'pH': 7.2,
    'Conductivity': 1200.0,
    'Nitrogen': 320.0,
    'Phosphorus': 28.0,
    'Potassium': 280.0,
    'Copper': 1.2,
    'Ferrous': 12.0,
    'Manganese': 8.5,
    'Sulphur': 18.0,
    'Zinc': 1.8,
    'LAI': 2.4,
    'TII': 35.0,
    'ARI': 0.12,
    'RBI': 0.85,
    'CRI': 1.4,
    'FAI': 0.65,
    'MRI': 1.1,
    'HCI': 1.5,
    'C/N_Ratio': 12.5,
  };

  void _runMultimodalSynthesis() async {
    setState(() => _isSynthesizing = true);
    final provider = Provider.of<AppProvider>(context, listen: false);

    try {
      final res = await provider.apiService.analyzeMultimodal(
        crop: _selectedCrop,
        isPairedSample: _isPairedSample,
        imageBytes: _imageBytes,
        filename: _filename,
        soilReadings: _soilReadings,
      );

      if (!mounted) return;
      setState(() => _analysisResult = res);

      // Refresh background history list
      provider.fetchHistory();
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.integratedError(localizedErrorDetails(e.toString(), l10n)),
            ),
            backgroundColor: AppTheme.alertRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSynthesizing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final inShell = MainNavigationShell.maybeOf(context) != null;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      drawer: const AgriAppDrawer(),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          AgriAdaptiveSliverHeader(
            title: l10n.integratedResultTitle,
            tagline: l10n.onboardingTitle3,
          ),
          SliverToBoxAdapter(
            child: AnimatedPageContent(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
              _buildIntroCard(),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionHeading(
                        '1',
                        l10n.integratedStepCrop,
                        Icons.eco_outlined,
                      ),
                      const SizedBox(height: 12),
                      CropSelectorDropdown(
                        selectedCrop: _selectedCrop,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedCrop = value);
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          l10n.integratedSameField,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          l10n.integratedSameFieldHint,
                          style: TextStyle(fontSize: 12),
                        ),
                        value: _isPairedSample,
                        activeThumbColor: AppTheme.primaryGreen,
                        onChanged: (value) =>
                            setState(() => _isPairedSample = value),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _sectionHeading(
                '2',
                l10n.integratedStepLeaf,
                Icons.add_photo_alternate_outlined,
              ),
              const SizedBox(height: 4),
              ImagePickerComponent(
                onImageSelected: (bytes, filename) => setState(() {
                  _imageBytes = bytes;
                  _filename = filename;
                }),
                onClear: () => setState(() {
                  _imageBytes = null;
                  _filename = null;
                }),
                selectedImageBytes: _imageBytes,
                selectedFilename: _filename,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionHeading(
                        '3',
                        l10n.integratedStepSoil,
                        Icons.terrain_outlined,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.integratedReadingsHint,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          _readingChip('pH', '${_soilReadings['pH']}'),
                          _readingChip(
                            'EC',
                            '${_soilReadings['Conductivity']} µS/cm',
                          ),
                          _readingChip(
                            'Nitrogen',
                            '${_soilReadings['Nitrogen']}',
                          ),
                          _readingChip(
                            'Phosphorus',
                            '${_soilReadings['Phosphorus']}',
                          ),
                          _readingChip(
                            'Potassium',
                            '${_soilReadings['Potassium']}',
                          ),
                          Chip(label: Text(l10n.integratedMoreReadings)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: _isSynthesizing ? null : _runMultimodalSynthesis,
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _isSynthesizing
                        ? const SizedBox(
                            key: ValueKey('advisory-loading'),
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.hub_rounded,
                            key: ValueKey('advisory-ready'),
                          ),
                  ),
                  label: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      _isSynthesizing
                          ? l10n.integratedCombining
                          : l10n.integratedGenerate,
                      key: ValueKey(_isSynthesizing),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (_analysisResult != null)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 360),
                  switchInCurve: Curves.easeOutCubic,
                  child: _buildResultSection(_analysisResult!),
                ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar:
          inShell ? null : const AgriFloatingBottomBar(currentIndex: 2),
    );
  }

  Widget _buildIntroCard() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryDarkGreen, AppTheme.secondaryGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white24,
            child: Icon(Icons.hub_rounded, color: Colors.white),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.integratedIntroTitle,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  l10n.integratedIntroDescription,
                  style: TextStyle(color: Colors.white70, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String step, String title, IconData icon) {
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: AppTheme.accentLight,
          child: Text(
            step,
            style: const TextStyle(
              color: AppTheme.primaryGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Icon(icon, color: AppTheme.primaryGreen, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppTheme.primaryDarkGreen,
            ),
          ),
        ),
      ],
    );
  }

  Widget _readingChip(String label, String value) {
    final l10n = AppLocalizations.of(context)!;
    return Chip(
      avatar: const Icon(Icons.check, size: 16, color: AppTheme.primaryGreen),
      label: Text('${localizedSoilFeature(label, l10n)}: $value'),
      backgroundColor: AppTheme.accentLight,
      side: BorderSide.none,
    );
  }

  Widget _buildResultSection(IntegratedAnalysisResult res) {
    final l10n = AppLocalizations.of(context)!;
    Color riskColor = AppTheme.accentLeaf;
    if (res.overallRiskLevel.toLowerCase() == 'moderate') {
      riskColor = Colors.orange;
    }
    if (res.overallRiskLevel.toLowerCase() == 'high') {
      riskColor = AppTheme.alertRed;
    }
    if (res.overallRiskLevel.toLowerCase() == 'severe') {
      riskColor = Colors.purple;
    }

    return Column(
      key: ValueKey(res.sampleId),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Overall Risk Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: riskColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: riskColor, width: 1.5),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.integratedSampleLabel(res.sampleId),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: riskColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      l10n.integratedRiskLabel(
                        localizedRisk(res.overallRiskLevel, l10n),
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l10n.integratedCropPaired(
                  localizedCrop(res.crop, l10n),
                  res.isPairedSample ? l10n.commonYes : l10n.commonNo,
                ),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Agronomic Summary
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.notes, color: AppTheme.primaryGreen),
                    SizedBox(width: 8),
                    Text(
                      l10n.integratedSummary,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  localizedIntegratedSummary(res.agronomicSummary, l10n),
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Warnings / Guardrails
        if (res.warnings.isNotEmpty) ...[
          Card(
            color: const Color(0xFFFFF3E0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFFFB74D)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: AppTheme.accentSalinity,
                      ),
                      SizedBox(width: 8),
                      Text(
                        l10n.integratedGuardrailAlerts,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppTheme.accentSalinity,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...res.warnings.map(
                    (w) => Padding(
                      padding: const EdgeInsets.only(bottom: 6.0),
                      child: Text(
                        localizedIntegratedWarning(w, l10n),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Fertilizer Prescriptions
        if (res.fertilizerPrescriptions.isNotEmpty) ...[
          Text(
            l10n.integratedFertilizerList,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppTheme.primaryDarkGreen,
            ),
          ),
          const SizedBox(height: 8),
          ...res.fertilizerPrescriptions.map((fp) {
            return Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppTheme.accentLight,
                  child: Icon(Icons.science, color: AppTheme.primaryGreen),
                ),
                title: Text(
                  '${localizedPrescriptionCategory(fp.prescriptionType, l10n)}: ${fp.recommendedChemical}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                subtitle: Text(
                  l10n.integratedRateAdvisory(fp.dosage, fp.advisory),
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => FertilizerDetailsScreen(
                        fertilizerItem: fp,
                        crop: res.crop,
                      ),
                    ),
                  );
                },
              ),
            );
          }),
          const SizedBox(height: 12),
        ],

        // Plant Protection Advisories
        if (res.plantProtectionAdvisory.isNotEmpty) ...[
          Text(
            l10n.integratedPlantProtectionTitle,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppTheme.primaryDarkGreen,
            ),
          ),
          const SizedBox(height: 8),
          ...res.plantProtectionAdvisory.map((pa) {
            return Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFEBEE),
                  child: Icon(Icons.shield, color: AppTheme.alertRed),
                ),
                title: Text(
                  pa.recommendedProtection,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                subtitle: Text(
                  l10n.prescriptionTargetDosage(
                    localizedDiagnosis(pa.targetCondition, l10n),
                    pa.dosage,
                  ),
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => FertilizerDetailsScreen(
                        protectionItem: pa,
                        crop: res.crop,
                      ),
                    ),
                  );
                },
              ),
            );
          }),
          const SizedBox(height: 16),
        ],

        // View Official PDF Report button
        ElevatedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PdfViewerScreen(
                  sampleId: res.sampleId,
                  reportUrl: res.reportUrl,
                  crop: res.crop,
                  overallRisk: res.overallRiskLevel,
                  agronomicSummary: res.agronomicSummary,
                ),
              ),
            );
          },
          icon: const Icon(Icons.picture_as_pdf),
          label: Text(AppLocalizations.of(context)!.commonViewReport),
        ),
      ],
    );
  }
}
