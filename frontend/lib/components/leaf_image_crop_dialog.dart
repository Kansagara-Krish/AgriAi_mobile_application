import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';

import '../constants/theme.dart';
import '../l10n/app_localizations.dart';

class LeafImageCropDialog extends StatefulWidget {
  const LeafImageCropDialog({super.key, required this.imageBytes});

  final Uint8List imageBytes;

  static Future<Uint8List?> show(
    BuildContext context, {
    required Uint8List imageBytes,
  }) {
    return Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => LeafImageCropDialog(imageBytes: imageBytes),
      ),
    );
  }

  @override
  State<LeafImageCropDialog> createState() => _LeafImageCropDialogState();
}

class _LeafImageCropDialogState extends State<LeafImageCropDialog> {
  final CropController _controller = CropController();
  bool _isCropping = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDarkGreen,
        foregroundColor: Colors.white,
        title: Text(l10n.imageCropTitleOptional),
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: l10n.imageUseFullImage,
          onPressed: _isCropping
              ? null
              : () => Navigator.of(context).pop(widget.imageBytes),
        ),
        actions: [
          TextButton(
            onPressed: _isCropping
                ? null
                : () => Navigator.of(context).pop(widget.imageBytes),
            child: Text(
              l10n.imageSkipCrop,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: const Color(0xFF121814),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.touch_app_rounded,
                  size: 16,
                  color: AppTheme.accentLeaf,
                ),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n.imageCropOptionalHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
              child: Crop(
                image: widget.imageBytes,
                controller: _controller,
                baseColor: Colors.black,
                maskColor: Colors.black54,
                initialRectBuilder: InitialRectBuilder.withBuilder((
                  viewportRect,
                  imageRect,
                ) {
                  final insetX = (imageRect.width * 0.08).clamp(16.0, 36.0);
                  final insetY = (imageRect.height * 0.08).clamp(16.0, 36.0);
                  return Rect.fromLTRB(
                    imageRect.left + insetX,
                    imageRect.top + insetY,
                    imageRect.right - insetX,
                    imageRect.bottom - insetY,
                  );
                }),
                cornerDotBuilder: (size, edgeAlignment) => Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  color: Colors.transparent,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppTheme.accentLeaf,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black45,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
                onCropped: (result) {
                  if (!mounted) return;
                  setState(() => _isCropping = false);
                  switch (result) {
                    case CropSuccess(:final croppedImage):
                      Navigator.of(context).pop(croppedImage);
                    case CropFailure(:final cause):
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Crop failed: $cause'),
                          backgroundColor: AppTheme.alertRed,
                        ),
                      );
                  }
                },
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              decoration: const BoxDecoration(
                color: Color(0xFF121814),
                border: Border(
                  top: BorderSide(color: Color(0xFF243028)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isCropping
                          ? null
                          : () => Navigator.of(context).pop(widget.imageBytes),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        side: const BorderSide(
                          color: Colors.white38,
                          width: 1.4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        l10n.imageUseFullImage,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isCropping
                          ? null
                          : () {
                              setState(() => _isCropping = true);
                              _controller.crop();
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: _isCropping
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.crop_rounded, size: 20),
                      label: Text(
                        l10n.imageCropAndSave,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
