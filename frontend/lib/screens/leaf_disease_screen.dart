import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../constants/theme.dart';
import '../components/animated_page_content.dart';
import '../components/image_picker_component.dart';
import '../components/crop_selector_dropdown.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import '../components/agri_floating_bottom_bar.dart';
import '../components/agri_adaptive_header.dart';
import '../components/agri_app_drawer.dart';
import 'disease_result_screen.dart';
import 'main_navigation_shell.dart';

class LeafDiseaseScreen extends StatefulWidget {
  const LeafDiseaseScreen({super.key});

  @override
  State<LeafDiseaseScreen> createState() => _LeafDiseaseScreenState();
}

class _LeafDiseaseScreenState extends State<LeafDiseaseScreen>
    with AutomaticKeepAliveClientMixin {
  String _selectedCrop = 'Guava';
  Uint8List? _imageBytes;
  String? _filename;
  bool _isDiagnosing = false;
  int _diagnosisStage = 0;

  @override
  bool get wantKeepAlive => true;

  void _onImageSelected(Uint8List bytes, String filename) {
    setState(() {
      _imageBytes = bytes;
      _filename = filename;
    });
  }

  void _onClearImage() {
    setState(() {
      _imageBytes = null;
      _filename = null;
    });
  }

  void _runInference() async {
    if (_imageBytes == null || _filename == null) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.diseaseSelectPhotoFirst)));
      return;
    }

    setState(() {
      _isDiagnosing = true;
      _diagnosisStage = 0;
    });
    final provider = Provider.of<AppProvider>(context, listen: false);

    try {
      await Future<void>.delayed(const Duration(milliseconds: 240));
      if (!mounted) return;
      setState(() => _diagnosisStage = 1);
      final result = await provider.apiService.predictLeafDisease(
        imageBytes: _imageBytes!,
        filename: _filename!,
        crop: _selectedCrop,
      );

      if (mounted) {
        setState(() => _diagnosisStage = 2);
        await Future<void>.delayed(const Duration(milliseconds: 280));
      }
      if (mounted) {
        provider.fetchHistory();
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DiseaseResultScreen(result: result),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.diseaseInferenceError(
                localizedErrorDetails(e.toString(), l10n),
              ),
            ),
            backgroundColor: AppTheme.alertRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDiagnosing = false);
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
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          if (!inShell)
            AgriAdaptiveSliverHeader(title: l10n.diseaseResultTitleScreen),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: AnimatedPageContent(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.diseaseTargetCrop,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppTheme.accentOnSurface(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    CropSelectorDropdown(
                      selectedCrop: _selectedCrop,
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedCrop = val);
                      },
                    ),
                    const SizedBox(height: 16),
                    ImagePickerComponent(
                      onImageSelected: _onImageSelected,
                      onClear: _onClearImage,
                      selectedImageBytes: _imageBytes,
                      selectedFilename: _filename,
                    ),
                    const SizedBox(height: 24),
                    if (_isDiagnosing) ...[
                      _buildDiagnosisProgress(context, l10n),
                      const SizedBox(height: 14),
                    ],
                    ElevatedButton.icon(
                      onPressed: (_isDiagnosing || _imageBytes == null)
                          ? null
                          : _runInference,
                      icon: _isDiagnosing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.center_focus_strong_rounded),
                      label: Text(
                        _isDiagnosing
                            ? l10n.diseaseRunningInference
                            : l10n.diseaseRunInference,
                      ),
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
          : const AgriFloatingBottomBar(currentIndex: 1),
    );
  }

  Widget _buildDiagnosisProgress(BuildContext context, AppLocalizations l10n) {
    final labels = [
      l10n.leafStagePreparingImage,
      l10n.leafStageCheckingLeaf,
      l10n.leafStagePreparingResult,
    ];
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSwitcher(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              child: Text(
                labels[_diagnosisStage],
                key: ValueKey(_diagnosisStage),
                style: TextStyle(
                  color: AppTheme.textPrimary(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: (_diagnosisStage + 1) / labels.length,
              minHeight: 5,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 12),
            Row(
              children: List.generate(labels.length, (index) {
                final complete = index < _diagnosisStage;
                final current = index == _diagnosisStage;
                final color = index <= _diagnosisStage
                    ? AppTheme.accentOnSurface(context)
                    : AppTheme.textSecondary(context).withValues(alpha: 0.65);
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index == labels.length - 1 ? 0 : 6,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          complete
                              ? Icons.check_circle_rounded
                              : current
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 16,
                          color: color,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          labels[index],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: color,
                            fontSize: 10,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
