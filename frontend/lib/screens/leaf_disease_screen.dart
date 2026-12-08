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

    setState(() => _isDiagnosing = true);
    final provider = Provider.of<AppProvider>(context, listen: false);

    try {
      final result = await provider.apiService.predictLeafDisease(
        imageBytes: _imageBytes!,
        filename: _filename!,
        crop: _selectedCrop,
      );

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
          AgriAdaptiveSliverHeader(
            title: l10n.diseaseVisionTitle,
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: AnimatedPageContent(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: _DiagnosisFlowStep(
                            number: '1',
                            label: l10n.diseaseStepCrop,
                            isActive: true,
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: _DiagnosisFlowConnector(),
                        ),
                        Expanded(
                          flex: 4,
                          child: _DiagnosisFlowStep(
                            number: '2',
                            label: l10n.diseaseStepPhoto,
                            isActive: _imageBytes != null,
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: _DiagnosisFlowConnector(),
                        ),
                        Expanded(
                          flex: 4,
                          child: _DiagnosisFlowStep(
                            number: '3',
                            label: l10n.diseaseStepAnalyze,
                            isActive: _isDiagnosing,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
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
      bottomNavigationBar:
          inShell ? null : const AgriFloatingBottomBar(currentIndex: 1),
    );
  }
}

class _DiagnosisFlowStep extends StatelessWidget {
  const _DiagnosisFlowStep({
    required this.number,
    required this.label,
    required this.isActive,
  });

  final String number;
  final String label;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final activeColor = AppTheme.accentOnSurface(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? activeColor : AppTheme.surfaceElevated(context),
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive ? activeColor : AppTheme.borderColor(context),
            ),
          ),
          child: Text(
            number,
            style: TextStyle(
              color: isActive ? Colors.white : AppTheme.textSecondary(context),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isActive
                ? AppTheme.textPrimary(context)
                : AppTheme.textSecondary(context),
            fontSize: 11,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            height: 1.15,
          ),
        ),
      ],
    );
  }
}

class _DiagnosisFlowConnector extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Divider(color: AppTheme.borderColor(context), thickness: 1),
  );
}
