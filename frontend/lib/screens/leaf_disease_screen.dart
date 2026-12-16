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
            title: l10n.diseaseResultTitleScreen,
          ),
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

