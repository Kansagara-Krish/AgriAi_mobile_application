import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../constants/theme.dart';
import '../components/animated_page_content.dart';
import '../components/crop_selector_dropdown.dart';
import '../components/agri_adaptive_header.dart';
import '../components/soil_lab_finder_button.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import 'settings_screen.dart';
import 'soil_result_screen.dart';

class SoilFormScreen extends StatefulWidget {
  const SoilFormScreen({super.key});

  @override
  State<SoilFormScreen> createState() => _SoilFormScreenState();
}

class _SoilFormScreenState extends State<SoilFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedCrop = 'Guava';
  bool _isAnalyzing = false;

  final Map<String, TextEditingController> _controllers = {};

  final List<String> _paramKeys = [
    'pH',
    'Conductivity',
    'Nitrogen',
    'Phosphorus',
    'Potassium',
    'Copper',
    'Ferrous',
    'Manganese',
    'Sulphur',
    'Zinc',
  ];

  @override
  void initState() {
    super.initState();
    for (var k in _paramKeys) {
      _controllers[k] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (var c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _submitAnalysis() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isAnalyzing = true);
    final provider = Provider.of<AppProvider>(context, listen: false);

    final Map<String, dynamic> readings = {};
    _controllers.forEach((k, c) {
      final val = double.tryParse(c.text.trim()) ?? 0.0;
      // UI accepts EC in dS/m; backend XGBoost model expects µS/cm (1 dS/m = 1000 µS/cm).
      readings[k] = k == 'Conductivity' ? val * 1000.0 : val;
    });

    try {
      final result = await provider.apiService.predictSoilHealth(
        crop: _selectedCrop,
        soilReadings: readings,
      );

      if (mounted) {
        provider.fetchHistory();
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => SoilResultScreen(result: result)),
        );
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        final errorMsg = localizedErrorDetails(e.toString(), l10n);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.soilAnalysisError(errorMsg)),
            backgroundColor: AppTheme.alertRed,
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: l10n.navSettings,
              textColor: Colors.white,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      floatingActionButton: const SoilLabFinderButton(),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          AgriAdaptiveSliverHeader(
            showBackButton: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                tooltip: l10n.soilClearInputs,
                onPressed: () {
                  for (final controller in _controllers.values) {
                    controller.clear();
                  }
                  setState(() {});
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: AnimatedPageContent(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildIntroCard(),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionHeader(l10n.soilSelectCrop, Icons.eco),
                              CropSelectorDropdown(
                                selectedCrop: _selectedCrop,
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedCrop = val);
                                  }
                                },
                              ),
                              const SizedBox(height: 16),
                              const SizedBox(height: 10),
                              _readingsProgress(l10n),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildFieldSection(
                        l10n.soilChemistrySection,
                        l10n.soilChemistryDescription,
                        Icons.science_outlined,
                        [
                          'pH',
                          'Conductivity',
                          'Nitrogen',
                          'Phosphorus',
                          'Potassium',
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildFieldSection(
                        l10n.soilAdvancedReadings,
                        l10n.soilMicronutrientsDescription,
                        Icons.grain,
                        const [
                          'Copper',
                          'Ferrous',
                          'Manganese',
                          'Sulphur',
                          'Zinc',
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 58,
                        child: ElevatedButton.icon(
                          onPressed: _isAnalyzing ? null : _submitAnalysis,
                          icon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: _isAnalyzing
                                ? const SizedBox(
                                    key: ValueKey('soil-loading'),
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.analytics_rounded,
                                    key: ValueKey('soil-ready'),
                                  ),
                          ),
                          label: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              _isAnalyzing
                                  ? l10n.soilAnalyzing
                                  : l10n.soilAnalyze,
                              key: ValueKey(_isAnalyzing),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _readingsProgress(AppLocalizations l10n) {
    final completed = _controllers.values.where((controller) {
      final value = double.tryParse(controller.text.trim());
      return value != null && value.isFinite;
    }).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.fact_check_outlined,
              size: 18,
              color: AppTheme.accentOnSurface(context),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.soilReadingsProgress(completed),
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: completed / _paramKeys.length,
            minHeight: 6,
            backgroundColor: AppTheme.borderColor(context)
                .withValues(alpha: 0.45),
            color: AppTheme.freshLeafGreen,
          ),
        ),
      ],
    );
  }

  Widget _buildIntroCard() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          const CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white24,
            child: Icon(Icons.monitor_heart_outlined, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.soilAssessment,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.soilAssessmentDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, height: 1.25),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.accentOnSurface(context)),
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

  Widget _buildFieldGrid(List<String> keys, AppLocalizations l10n) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 155).floor().clamp(1, 3);
        const spacing = 10.0;
        final fieldWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: 8,
          children: keys.map((key) {
            return SizedBox(
              width: fieldWidth,
              child: TextFormField(
                controller: _controllers[key],
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: _localizedParameterName(key, l10n),
                  suffixText: _unitForParameter(key),
                  prefixIcon: Icon(_iconForParameter(key), size: 19),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.commonRequired;
                  }
                  final parsed = double.tryParse(value.trim());
                  if (parsed == null || !parsed.isFinite) {
                    return l10n.commonEnterNumber;
                  }
                  if (key == 'pH' && (parsed < 0 || parsed > 14)) {
                    return l10n.soilPhRangeError;
                  }
                  if (key != 'pH' && parsed < 0) {
                    return l10n.soilNonNegativeError;
                  }
                  return null;
                },
                onChanged: (_) => setState(() {}),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildFieldSection(
    String title,
    String description,
    IconData icon,
    List<String> keys,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader(title, icon),
            const SizedBox(height: 4),
            Text(description, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            _buildFieldGrid(keys, l10n),
          ],
        ),
      ),
    );
  }

  String _unitForParameter(String key) {
    return switch (key) {
      'pH' => '0–14',
      'Conductivity' => 'dS/m',
      'Nitrogen' || 'Phosphorus' || 'Potassium' => 'kg/ha',
      'Copper' || 'Ferrous' || 'Manganese' || 'Sulphur' || 'Zinc' => 'ppm',
      _ => '',
    };
  }

  IconData _iconForParameter(String key) => switch (key) {
    'pH' => Icons.science_outlined,
    'Conductivity' => Icons.bolt_outlined,
    'Nitrogen' => Icons.eco_outlined,
    'Phosphorus' => Icons.grain_outlined,
    'Potassium' => Icons.spa_outlined,
    'Copper' => Icons.circle_outlined,
    'Ferrous' => Icons.water_drop_outlined,
    'Manganese' => Icons.terrain_outlined,
    'Sulphur' => Icons.brightness_5_outlined,
    'Zinc' => Icons.hexagon_outlined,
    _ => Icons.science_outlined,
  };

  String _localizedParameterName(String key, AppLocalizations l10n) {
    return switch (key) {
      'pH' => l10n.soilPh,
      'Conductivity' => l10n.soilConductivity,
      'Nitrogen' => l10n.soilNitrogen,
      'Phosphorus' => l10n.soilPhosphorus,
      'Potassium' => l10n.soilPotassium,
      'Copper' => l10n.soilCopper,
      'Ferrous' => l10n.soilFerrous,
      'Manganese' => l10n.soilManganese,
      'Sulphur' => l10n.soilSulphur,
      'Zinc' => l10n.soilZinc,
      'LAI' => l10n.soilLai,
      'TII' => l10n.soilTii,
      'ARI' => l10n.soilAri,
      'RBI' => l10n.soilRbi,
      'CRI' => l10n.soilCri,
      'FAI' => l10n.soilFai,
      'MRI' => l10n.soilMri,
      'HCI' => l10n.soilHci,
      'C/N_Ratio' => l10n.soilCnRatio,
      _ => key,
    };
  }
}
