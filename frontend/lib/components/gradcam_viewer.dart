import 'dart:convert';

import 'package:flutter/material.dart';

import '../constants/theme.dart';
import '../l10n/app_localizations.dart';

enum _GradCamMode { heatmap, original, sideBySide }

class GradCamViewer extends StatefulWidget {
  final String? gradcamBase64;
  final String? gradcamUrl;
  final String? originalImageUrl;

  const GradCamViewer({
    super.key,
    this.gradcamBase64,
    this.gradcamUrl,
    this.originalImageUrl,
  });

  @override
  State<GradCamViewer> createState() => _GradCamViewerState();
}

class _GradCamViewerState extends State<GradCamViewer> {
  _GradCamMode _mode = _GradCamMode.heatmap;

  bool get _hasHeatmap =>
      (widget.gradcamBase64?.isNotEmpty ?? false) ||
      (widget.gradcamUrl?.isNotEmpty ?? false);

  bool get _hasOriginal => widget.originalImageUrl?.isNotEmpty ?? false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!_hasHeatmap && !_hasOriginal) {
      return Card(
        color: AppTheme.surfaceTint(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            l10n.gradcamUnavailable,
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: AppTheme.textPrimary(context),
            ),
          ),
        ),
      );
    }

    final activeMode = !_hasHeatmap && _mode != _GradCamMode.original
        ? _GradCamMode.original
        : !_hasOriginal && _mode == _GradCamMode.sideBySide
        ? _GradCamMode.heatmap
        : _mode;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildModeSelector(l10n),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: _buildActiveImage(activeMode, l10n),
            ),
            if (activeMode != _GradCamMode.original) ...[
              const SizedBox(height: 10),
              _buildLegend(l10n),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildModeSelector(AppLocalizations l10n) {
    return Row(
      children: [
        if (_hasHeatmap)
          Expanded(
            child: _modeButton(
              mode: _GradCamMode.heatmap,
              label: l10n.gradcamOnly,
              icon: Icons.visibility_outlined,
            ),
          ),
        if (_hasHeatmap && _hasOriginal) const SizedBox(width: 6),
        if (_hasOriginal)
          Expanded(
            child: _modeButton(
              mode: _GradCamMode.original,
              label: l10n.gradcamOriginal,
              icon: Icons.image_outlined,
            ),
          ),
        if (_hasHeatmap && _hasOriginal) const SizedBox(width: 6),
        if (_hasHeatmap && _hasOriginal)
          Expanded(
            child: _modeButton(
              mode: _GradCamMode.sideBySide,
              label: l10n.gradcamCompare,
              icon: Icons.compare_rounded,
            ),
          ),
      ],
    );
  }

  Widget _modeButton({
    required _GradCamMode mode,
    required String label,
    required IconData icon,
  }) {
    final selected = _mode == mode;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected
            ? AppTheme.surfaceTint(context)
            : AppTheme.surfaceElevated(context),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _mode = mode),
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? AppTheme.accentOnSurface(context)
                    : AppTheme.borderColor(context),
                width: selected ? 1.4 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 19, color: AppTheme.accentOnSurface(context)),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.textPrimary(context),
                    fontSize: 10.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveImage(_GradCamMode mode, AppLocalizations l10n) {
    if (mode == _GradCamMode.sideBySide) {
      return Row(
        key: const ValueKey('gradcam-side-by-side'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _imagePanel(
              label: l10n.gradcamOriginal,
              image: _buildOriginalImage(l10n, height: 228, fit: BoxFit.cover),
              height: 228,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _imagePanel(
              label: l10n.gradcamOnly,
              image: _buildHeatmapImage(l10n, height: 228, fit: BoxFit.cover),
              height: 228,
            ),
          ),
        ],
      );
    }

    final isOriginal = mode == _GradCamMode.original;
    return _imagePanel(
      key: ValueKey(isOriginal ? 'gradcam-original' : 'gradcam-heatmap'),
      label: isOriginal ? l10n.gradcamOriginal : l10n.gradcamOnly,
      image: isOriginal
          ? _buildOriginalImage(l10n, height: 320)
          : _buildHeatmapImage(l10n, height: 320),
      height: 320,
    );
  }

  Widget _imagePanel({
    Key? key,
    required String label,
    required Widget image,
    required double height,
  }) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppTheme.textSecondary(context),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Container(
            height: height,
            width: double.infinity,
            color: AppTheme.surfaceElevated(context),
            alignment: Alignment.center,
            child: image,
          ),
        ),
      ],
    );
  }

  Widget _buildHeatmapImage(
    AppLocalizations l10n, {
    required double height,
    BoxFit fit = BoxFit.contain,
  }) {
    final base64Image = widget.gradcamBase64;
    if (base64Image != null && base64Image.isNotEmpty) {
      try {
        return Image.memory(
          base64Decode(base64Image),
          fit: fit,
          width: double.infinity,
          height: height,
        );
      } catch (_) {
        return _imageError(l10n.gradcamRenderFailed);
      }
    }
    final url = widget.gradcamUrl;
    if (url == null || url.isEmpty) return _imageError(l10n.gradcamUnavailable);
    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: height,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const Center(child: CircularProgressIndicator()),
      errorBuilder: (_, _, _) => _imageError(l10n.gradcamLoadFailed),
    );
  }

  Widget _buildOriginalImage(
    AppLocalizations l10n, {
    required double height,
    BoxFit fit = BoxFit.contain,
  }) {
    final url = widget.originalImageUrl;
    if (url == null || url.isEmpty) return _imageError(l10n.gradcamLoadFailed);
    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: height,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const Center(child: CircularProgressIndicator()),
      errorBuilder: (_, _, _) => _imageError(l10n.gradcamLoadFailed),
    );
  }

  Widget _imageError(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 12),
      ),
    ),
  );

  Widget _buildLegend(AppLocalizations l10n) {
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        _buildLegendItem(Colors.red, l10n.gradcamHighInfluence),
        _buildLegendItem(Colors.blue, l10n.gradcamHealthyBackground),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: AppTheme.textPrimary(context)),
        ),
      ],
    );
  }
}
