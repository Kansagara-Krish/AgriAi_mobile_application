import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../constants/theme.dart';
import '../components/animated_page_content.dart';
import '../components/crop_selector_dropdown.dart';
import '../components/agri_adaptive_header.dart';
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
  String _selectedPreset = 'healthy';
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
    _loadTypicalDefaults();
  }

  @override
  void dispose() {
    for (var c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _loadTypicalDefaults({bool refresh = false}) {
    final defaults = {
      'pH': '7.2',
      'Conductivity': '1.20',
      'Nitrogen': '195.1',
      'Phosphorus': '45.2',
      'Potassium': '213.0',
      'Copper': '0.63',
      'Ferrous': '5.09',
      'Manganese': '6.38',
      'Sulphur': '40.3',
      'Zinc': '1.33',
    };
    defaults.forEach((k, v) {
      _controllers[k]?.text = v;
    });
    _selectedPreset = 'healthy';
    if (refresh && mounted) setState(() {});
  }

  void _loadSalinityLockoutPreset() {
    _controllers['Conductivity']?.text = '2.65';
    _controllers['pH']?.text = '8.6';
    _controllers['Nitrogen']?.text = '180.0';
    _controllers['Phosphorus']?.text = '12.0';
    _controllers['Potassium']?.text = '150.0';
    _controllers['Copper']?.text = '0.63';
    _controllers['Ferrous']?.text = '5.10';
    _controllers['Manganese']?.text = '6.38';
    _controllers['Sulphur']?.text = '10.0';
    _controllers['Zinc']?.text = '0.5';
    setState(() => _selectedPreset = 'salinity');
  }

  void _loadDeficientPreset() {
    _controllers['Conductivity']?.text = '0.65';
    _controllers['pH']?.text = '6.2';
    _controllers['Nitrogen']?.text = '120.0';
    _controllers['Phosphorus']?.text = '8.0';
    _controllers['Potassium']?.text = '110.0';
    _controllers['Copper']?.text = '0.63';
    _controllers['Ferrous']?.text = '5.10';
    _controllers['Manganese']?.text = '6.38';
    _controllers['Sulphur']?.text = '8.0';
    _controllers['Zinc']?.text = '0.4';
    setState(() => _selectedPreset = 'deficient');
  }

  void _applyQuickLevel(String level) {
    final values = switch (level) {
      'low' => {
          'pH': '5.8',
          'Conductivity': '0.55',
          'Nitrogen': '140.0',
          'Phosphorus': '12.0',
          'Potassium': '120.0',
          'Copper': '0.63',
          'Ferrous': '5.10',
          'Manganese': '6.38',
          'Sulphur': '8.0',
          'Zinc': '0.5',
        },
      'high' => {
          'pH': '8.4',
          'Conductivity': '2.65',
          'Nitrogen': '520.0',
          'Phosphorus': '55.0',
          'Potassium': '340.0',
          'Copper': '0.63',
          'Ferrous': '5.10',
          'Manganese': '6.38',
          'Sulphur': '42.0',
          'Zinc': '3.0',
        },
      _ => {
          'pH': '7.2',
          'Conductivity': '1.20',
          'Nitrogen': '195.1',
          'Phosphorus': '45.2',
          'Potassium': '213.0',
          'Copper': '0.63',
          'Ferrous': '5.09',
          'Manganese': '6.38',
          'Sulphur': '40.3',
          'Zinc': '1.33',
        },
    };
    values.forEach((k, v) {
      _controllers[k]?.text = v;
    });
    setState(() => _selectedPreset = 'level_$level');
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
            content: Text(
              l10n.soilAnalysisError(errorMsg),
            ),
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
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          AgriAdaptiveSliverHeader(
            showBackButton: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                tooltip: l10n.soilResetDefaults,
                onPressed: () => _loadTypicalDefaults(refresh: true),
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
                        Text(
                          l10n.soilStartWithSample,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              avatar: const Icon(
                                Icons.check_circle_outline,
                                size: 18,
                              ),
                              label: Text(l10n.soilHealthyPreset),
                              selected: _selectedPreset == 'healthy',
                              onSelected: (_) =>
                                  _loadTypicalDefaults(refresh: true),
                            ),
                            ChoiceChip(
                              avatar: const Icon(
                                Icons.warning_amber,
                                size: 18,
                                color: AppTheme.accentSalinity,
                              ),
                              label: Text(l10n.soilSalinityPreset),
                              selected: _selectedPreset == 'salinity',
                              onSelected: (_) => _loadSalinityLockoutPreset(),
                            ),
                            ChoiceChip(
                              avatar: const Icon(
                                Icons.trending_down_rounded,
                                size: 18,
                                color: AppTheme.alertRed,
                              ),
                              label: Text(l10n.soilDeficientPreset),
                              selected: _selectedPreset == 'deficient',
                              onSelected: (_) => _loadDeficientPreset(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.soilQuickFillLabel,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: [
                            ChoiceChip(
                              label: Text(l10n.soilLevelLow),
                              selected: _selectedPreset == 'level_low',
                              onSelected: (_) => _applyQuickLevel('low'),
                            ),
                            ChoiceChip(
                              label: Text(l10n.soilLevelMedium),
                              selected: _selectedPreset == 'level_medium',
                              onSelected: (_) => _applyQuickLevel('medium'),
                            ),
                            ChoiceChip(
                              label: Text(l10n.soilLevelHigh),
                              selected: _selectedPreset == 'level_high',
                              onSelected: (_) => _applyQuickLevel('high'),
                            ),
                          ],
                        ),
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
                Card(
                  child: ExpansionTile(
                    initiallyExpanded: false,
                    leading: Icon(
                      Icons.grain,
                      size: 20,
                      color: AppTheme.accentOnSurface(context),
                    ),
                    title: Text(
                      l10n.soilAdvancedReadings,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppTheme.accentOnSurface(context),
                      ),
                    ),
                    subtitle: Text(
                      l10n.soilMicronutrientsDescription,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    children: [
                      _buildFieldGrid(
                        const [
                          'Copper',
                          'Ferrous',
                          'Manganese',
                          'Sulphur',
                          'Zinc',
                        ],
                        l10n,
                      ),
                    ],
                  ),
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
                        _isAnalyzing ? l10n.soilAnalyzing : l10n.soilAnalyze,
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
            child: Icon(Icons.monitor_heart_outlined, color: Colors.white),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.soilAssessment,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  l10n.soilAssessmentDescription,
                  style: TextStyle(color: Colors.white70, height: 1.35),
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
        final columns = (constraints.maxWidth / 155).floor().clamp(
          1,
          3,
        );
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
                  helperText: _idealRangeForParameter(key, l10n),
                  helperMaxLines: 2,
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
                  if (double.tryParse(value.trim()) == null) {
                    return l10n.commonEnterNumber;
                  }
                  return null;
                },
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

  String _idealRangeForParameter(String key, AppLocalizations l10n) {
    final range = switch (key) {
      'pH' => '6.5–7.5',
      'Conductivity' => '0.5–2.0 dS/m',
      'Nitrogen' => '280–560 kg/ha',
      'Phosphorus' => '25–50 kg/ha',
      'Potassium' => '140–280 kg/ha',
      'Copper' => '',
      'Manganese' => '',
      'Sulphur' => '10–45 ppm',
      'Zinc' => '0.6–2.0 ppm',
      'Ferrous' => '4.5–15.0 ppm',
      _ => '',
    };
    return range.isEmpty ? '' : l10n.integratedIdealRange(range);
  }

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
