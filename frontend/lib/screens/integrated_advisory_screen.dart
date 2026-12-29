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
import '../components/soil_lab_finder_button.dart';
import '../components/agri_app_drawer.dart';
import '../components/whatsapp_report_button.dart';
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
  bool _includeSoilData = true;
  IntegratedAnalysisResult? _analysisResult;

  final Map<String, TextEditingController> _soilControllers = {};

  @override
  bool get wantKeepAlive => true;

  static const Map<String, double> _defaultSoilReadings = {
    'pH': 7.2,
    'Conductivity': 1.20,
    'Nitrogen': 320.0,
    'Phosphorus': 28.0,
    'Potassium': 280.0,
    'Sulphur': 18.0,
    'Zinc': 1.8,
    'Ferrous': 12.0,
  };

  @override
  void initState() {
    super.initState();
    for (final entry in _defaultSoilReadings.entries) {
      _soilControllers[entry.key] = TextEditingController(
        text: entry.value.toString(),
      );
    }
  }

  @override
  void dispose() {
    for (final c in _soilControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _applySoilPreset(String preset) {
    final values = Map<String, double>.from(_defaultSoilReadings);
    if (preset == 'saline') {
      values['pH'] = 8.5;
      values['Conductivity'] = 2.65;
      values['Nitrogen'] = 140.0;
      values['Phosphorus'] = 10.0;
    } else if (preset == 'deficient') {
      values['pH'] = 6.3;
      values['Conductivity'] = 0.65;
      values['Nitrogen'] = 120.0;
      values['Phosphorus'] = 8.0;
      values['Potassium'] = 110.0;
      values['Zinc'] = 0.4;
    }
    setState(() {
      for (final entry in values.entries) {
        _soilControllers[entry.key]?.text = entry.value.toString();
      }
    });
  }

  Map<String, double> _collectSoilReadings() {
    final out = <String, double>{};
    for (final entry in _defaultSoilReadings.entries) {
      final raw = _soilControllers[entry.key]?.text.trim() ?? '';
      final val = double.tryParse(raw) ?? entry.value;
      // UI displays EC in dS/m; backend model expects µS/cm (1 dS/m = 1000 µS/cm).
      out[entry.key] = entry.key == 'Conductivity' ? val * 1000.0 : val;
    }
    return out;
  }

  void _runMultimodalSynthesis() async {
    setState(() => _isSynthesizing = true);
    final provider = Provider.of<AppProvider>(context, listen: false);

    try {
      final res = await provider.apiService.analyzeMultimodal(
        crop: _selectedCrop,
        isPairedSample: _isPairedSample,
        imageBytes: _imageBytes,
        filename: _filename,
        soilReadings: _includeSoilData ? _collectSoilReadings() : null,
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
      drawerEnableOpenDragGesture: !inShell,
      drawer: inShell ? null : const AgriAppDrawer(),
      floatingActionButton: const SoilLabFinderButton(),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          if (!inShell) AgriAdaptiveSliverHeader(),
          SliverToBoxAdapter(
            child: AnimatedPageContent(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildIntroCard(),
                    const SizedBox(height: 14),
                    _buildProgressStepHeader(l10n),
                    const SizedBox(height: 14),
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
                    ImagePickerComponent(
                      header: _sectionHeading(
                        '2',
                        l10n.integratedStepLeaf,
                        Icons.add_photo_alternate_outlined,
                      ),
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
                            Row(
                              children: [
                                Expanded(
                                  child: _sectionHeading(
                                    '3',
                                    l10n.integratedStepSoil,
                                    Icons.terrain_outlined,
                                  ),
                                ),
                                Switch(
                                  value: _includeSoilData,
                                  activeThumbColor: AppTheme.primaryGreen,
                                  onChanged: (v) =>
                                      setState(() => _includeSoilData = v),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.integratedReadingsHint,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            if (_includeSoilData) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  ActionChip(
                                    label: Text(l10n.soilHealthyPreset),
                                    onPressed: () =>
                                        _applySoilPreset('healthy'),
                                  ),
                                  ActionChip(
                                    label: Text(l10n.integratedSalinePreset),
                                    onPressed: () => _applySoilPreset('saline'),
                                  ),
                                  ActionChip(
                                    label: Text(l10n.soilDeficientPreset),
                                    onPressed: () =>
                                        _applySoilPreset('deficient'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              _buildSoilFieldGrid(const [
                                'pH',
                                'Conductivity',
                                'Nitrogen',
                                'Phosphorus',
                                'Potassium',
                              ], l10n),
                              const SizedBox(height: 8),
                              ExpansionTile(
                                tilePadding: EdgeInsets.zero,
                                title: Text(
                                  l10n.integratedMoreReadings,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.accentOnSurface(context),
                                  ),
                                ),
                                children: [
                                  const SizedBox(height: 8),
                                  _buildSoilFieldGrid(const [
                                    'Sulphur',
                                    'Zinc',
                                    'Ferrous',
                                  ], l10n),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 58,
                      child: ElevatedButton.icon(
                        onPressed: _isSynthesizing
                            ? null
                            : _runMultimodalSynthesis,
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
      bottomNavigationBar: inShell
          ? null
          : const AgriFloatingBottomBar(currentIndex: 2),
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

  Widget _buildProgressStepHeader(AppLocalizations l10n) {
    final completedSteps =
        1 + (_imageBytes != null ? 1 : 0) + (_includeSoilData ? 1 : 0);
    final progress = completedSteps / 3.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.integratedProgressStep(completedSteps.toString(), '3'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.accentOnSurface(context),
              ),
            ),
            Text(
              '${(progress * 100).round()}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 7,
              backgroundColor: AppTheme.surfaceTint(context),
              valueColor: AlwaysStoppedAnimation<Color>(
                AppTheme.accentOnSurface(context),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionHeading(String step, String title, IconData icon) {
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: AppTheme.surfaceTint(context),
          child: Text(
            step,
            style: TextStyle(
              color: AppTheme.accentOnSurface(context),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Icon(icon, color: AppTheme.accentOnSurface(context), size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppTheme.accentOnSurface(context),
            ),
          ),
        ),
      ],
    );
  }

  String _unitForSoilFeature(String key) {
    return switch (key) {
      'pH' => '0–14',
      'Conductivity' => 'dS/m',
      'Nitrogen' || 'Phosphorus' || 'Potassium' => 'kg/ha',
      'Sulphur' || 'Zinc' || 'Ferrous' => 'ppm',
      _ => '',
    };
  }

  String _idealRangeForSoilFeature(String key, AppLocalizations l10n) {
    final range = switch (key) {
      'pH' => '6.5–7.5',
      'Conductivity' => '0.5–2.0 dS/m',
      'Nitrogen' => '280–560 kg/ha',
      'Phosphorus' => '25–50 kg/ha',
      'Potassium' => '140–280 kg/ha',
      'Sulphur' => '10–45 ppm',
      'Zinc' => '0.6–2.0 ppm',
      'Ferrous' => '4.5–15.0 ppm',
      _ => '',
    };
    return range.isEmpty ? '' : l10n.integratedIdealRange(range);
  }

  Widget _buildSoilFieldGrid(List<String> keys, AppLocalizations l10n) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCols = constraints.maxWidth >= 320;
        final itemWidth = twoCols
            ? (constraints.maxWidth - 10) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: keys.map((key) {
            return SizedBox(
              width: itemWidth,
              child: TextFormField(
                controller: _soilControllers[key],
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: localizedSoilFeature(key, l10n),
                  suffixText: _unitForSoilFeature(key),
                  helperText: _idealRangeForSoilFeature(key, l10n),
                  helperMaxLines: 2,
                  isDense: true,
                ),
              ),
            );
          }).toList(),
        );
      },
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
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Agronomic Summary
        Row(
          children: [
            Icon(Icons.notes, color: AppTheme.accentOnSurface(context)),
            const SizedBox(width: 8),
            Text(
              l10n.integratedSummary,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppTheme.accentOnSurface(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          localizedIntegratedSummary(res.agronomicSummary, l10n),
          style: TextStyle(
            fontSize: 14,
            height: 1.45,
            color: AppTheme.textPrimary(context),
          ),
        ),
        const Divider(height: 28),

        // Warnings / Guardrails
        if (res.warnings.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.isDark(context)
                  ? const Color(0xFF2D2212)
                  : const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(12),
              border: const Border(
                left: BorderSide(color: AppTheme.accentSalinity, width: 4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppTheme.accentSalinity,
                    ),
                    const SizedBox(width: 8),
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
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                      softWrap: true,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 28),
        ],

        // Fertilizer Prescriptions
        if (res.fertilizerPrescriptions.isNotEmpty) ...[
          Text(
            l10n.integratedFertilizerList,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppTheme.accentOnSurface(context),
            ),
          ),
          const SizedBox(height: 8),
          ...res.fertilizerPrescriptions.map((fp) {
            return Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.surfaceTint(context),
                    child: Icon(
                      Icons.eco_rounded,
                      color: AppTheme.accentOnSurface(context),
                    ),
                  ),
                  title: Text(
                    '${localizedPrescriptionCategory(fp.prescriptionType, l10n)}: ${localizedAgronomyText(fp.recommendedChemical, l10n)}',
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
                const Divider(height: 1),
              ],
            );
          }),
          const SizedBox(height: 16),
        ],

        // Plant Protection Advisories
        if (res.plantProtectionAdvisory.isNotEmpty) ...[
          Text(
            l10n.integratedPlantProtectionTitle,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppTheme.accentOnSurface(context),
            ),
          ),
          const SizedBox(height: 8),
          ...res.plantProtectionAdvisory.map((pa) {
            return Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.isDark(context)
                        ? const Color(0xFF3A1E1E)
                        : const Color(0xFFFFEBEE),
                    child: const Icon(
                      Icons.shield_outlined,
                      color: AppTheme.alertRed,
                    ),
                  ),
                  title: Text(
                    localizedAgronomyText(pa.recommendedProtection, l10n),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Text(
                    l10n.prescriptionTargetDosage(
                      localizedDiagnosis(pa.targetCondition, l10n),
                      localizedAgronomyText(pa.dosage, l10n),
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
                const Divider(height: 1),
              ],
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
        const SizedBox(height: 12),
        WhatsAppReportButton(
          sampleId: res.sampleId,
          crop: localizedCrop(res.crop, l10n),
        ),
      ],
    );
  }
}
