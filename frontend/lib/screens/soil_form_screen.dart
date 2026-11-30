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
    'LAI',
    'TII',
    'ARI',
    'RBI',
    'CRI',
    'FAI',
    'MRI',
    'HCI',
    'C/N_Ratio',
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
      'Conductivity': '1200.0',
      'Nitrogen': '320.0',
      'Phosphorus': '28.0',
      'Potassium': '280.0',
      'Copper': '1.2',
      'Ferrous': '12.0',
      'Manganese': '8.5',
      'Sulphur': '18.0',
      'Zinc': '1.8',
      'LAI': '2.4',
      'TII': '35.0',
      'ARI': '0.12',
      'RBI': '0.85',
      'CRI': '1.4',
      'FAI': '0.65',
      'MRI': '1.1',
      'HCI': '1.5',
      'C/N_Ratio': '12.5',
    };
    defaults.forEach((k, v) {
      _controllers[k]?.text = v;
    });
    _selectedPreset = 'healthy';
    if (refresh && mounted) setState(() {});
  }

  void _loadSalinityLockoutPreset() {
    _controllers['Conductivity']?.text = '2650.0';
    _controllers['pH']?.text = '8.6';
    _controllers['Nitrogen']?.text = '180.0';
    _controllers['Phosphorus']?.text = '12.0';
    _controllers['Potassium']?.text = '150.0';
    setState(() => _selectedPreset = 'salinity');
  }

  void _submitAnalysis() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isAnalyzing = true);
    final provider = Provider.of<AppProvider>(context, listen: false);

    final Map<String, dynamic> readings = {};
    _controllers.forEach((k, c) {
      readings[k] = double.tryParse(c.text.trim()) ?? 0.0;
    });

    try {
      final result = await provider.apiService.predictSoilHealth(
        crop: _selectedCrop,
        soilReadings: readings,
      );

      if (mounted) {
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
            title: l10n.soilScreenTitle,
            tagline: l10n.onboardingTitle2,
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
                    'C/N_Ratio',
                  ],
                ),
                _buildFieldSection(
                  l10n.soilSectionMicro,
                  l10n.soilMicronutrientsDescription,
                  Icons.grain,
                  ['Copper', 'Ferrous', 'Manganese', 'Sulphur', 'Zinc'],
                ),
                _buildFieldSection(
                  l10n.soilSectionSpectral,
                  l10n.soilSpectralDescription,
                  Icons.satellite_alt,
                  ['LAI', 'TII', 'ARI', 'RBI', 'CRI', 'FAI', 'MRI', 'HCI'],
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
        Icon(icon, size: 20, color: AppTheme.primaryGreen),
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
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = (constraints.maxWidth / 155).floor().clamp(
                  1,
                  3,
                );
                final spacing = 10.0;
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
            ),
          ],
        ),
      ),
    );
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
