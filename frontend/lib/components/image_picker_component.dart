import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import 'leaf_image_crop_dialog.dart';

typedef ImagePickCallback = Future<XFile?> Function(ImageSource source);

class ImagePickerComponent extends StatefulWidget {
  const ImagePickerComponent({
    super.key,
    required this.onImageSelected,
    this.onClear,
    this.selectedImageBytes,
    this.selectedFilename,
    this.pickImage,
    this.header,
  });

  final void Function(Uint8List bytes, String filename) onImageSelected;
  final VoidCallback? onClear;
  final Uint8List? selectedImageBytes;
  final String? selectedFilename;
  final ImagePickCallback? pickImage;
  final Widget? header;

  @override
  State<ImagePickerComponent> createState() => _ImagePickerComponentState();
}

class _ImagePickerComponentState extends State<ImagePickerComponent> {
  bool _isPickingImage = false;

  Future<void> _pickImage(ImageSource source) async {
    if (_isPickingImage) return;
    setState(() => _isPickingImage = true);

    try {
      final image = await (widget.pickImage ?? _pickFromDevice)(source);
      if (image == null || !mounted) return;

      final bytes = await image.readAsBytes();
      if (bytes.isEmpty) {
        throw const FormatException('The selected image is empty.');
      }
      Uint8List finalBytes = bytes;
      if (widget.pickImage == null && mounted) {
        final cropped = await LeafImageCropDialog.show(
          context,
          imageBytes: bytes,
        );
        if (!mounted) return;
        if (cropped != null && cropped.isNotEmpty) {
          finalBytes = cropped;
        }
      }
      widget.onImageSelected(finalBytes, image.name);
    } on PlatformException catch (error) {
      if (mounted) {
        _showPickerError(error.message ?? error.code);
      }
    } on FormatException catch (error) {
      if (mounted) _showPickerError(error.message);
    } on Exception catch (error) {
      if (mounted) _showPickerError(error.toString());
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  Future<void> _cropExistingImage(Uint8List bytes) async {
    final cropped = await LeafImageCropDialog.show(
      context,
      imageBytes: bytes,
    );
    if (!mounted || cropped == null || cropped.isEmpty) return;
    widget.onImageSelected(
      cropped,
      widget.selectedFilename ?? 'cropped_leaf.jpg',
    );
  }

  Future<XFile?> _pickFromDevice(ImageSource source) {
    return ImagePicker().pickImage(
      source: source,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 90,
      requestFullMetadata: false,
    );
  }

  void _showPickerError(String details) {
    final l10n = AppLocalizations.of(context);
    final errorMsg = l10n != null ? l10n.imagePickerError(details) : 'Image picker error: $details';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMsg),
        backgroundColor: AppTheme.alertRed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final imageBytes = widget.selectedImageBytes;
    final hasImage = imageBytes != null;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.header != null) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: widget.header!,
              ),
              const SizedBox(height: 12),
            ],
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: hasImage
                  ? _buildSelectedImage(imageBytes)
                  : _buildEmptyState(),
            ),
            if (hasImage) ...[
              const SizedBox(height: 10),
              Text(
                l10n?.imageSelected ?? 'Selected leaf image',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.accentOnSurface(context),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cropButton = OutlinedButton.icon(
                    onPressed: _isPickingImage
                        ? null
                        : () => _cropExistingImage(imageBytes),
                    icon: const Icon(Icons.crop, size: 18),
                    label: Text(l10n?.imageCrop ?? 'Crop'),
                  );
                  final removeButton = TextButton.icon(
                    onPressed: _isPickingImage ? null : widget.onClear,
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l10n?.imageRemove ?? 'Remove'),
                  );
                  final replaceButton = OutlinedButton.icon(
                    onPressed: _isPickingImage
                        ? null
                        : () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(l10n?.imageChooseAnother ?? 'Choose another'),
                  );

                  if (constraints.maxWidth < 390) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        cropButton,
                        const SizedBox(height: 6),
                        if (widget.onClear != null) removeButton,
                        replaceButton,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: cropButton),
                      const SizedBox(width: 6),
                      if (widget.onClear != null) Expanded(child: removeButton),
                      Expanded(child: replaceButton),
                    ],
                  );
                },
              ),
            ] else ...[
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final buttons = [
                    ElevatedButton.icon(
                      onPressed: _isPickingImage
                          ? null
                          : () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined, size: 19),
                      label: Text(l10n?.imageTakePhoto ?? 'Take photo'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _isPickingImage
                          ? null
                          : () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: 19),
                      label: Text(l10n?.imageChooseGallery ?? 'Choose from gallery'),
                    ),
                  ];

                  if (constraints.maxWidth < 390) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        buttons[0],
                        const SizedBox(height: 8),
                        buttons[1],
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: buttons[0]),
                      const SizedBox(width: 10),
                      Expanded(child: buttons[1]),
                    ],
                  );
                },
              ),
            ],
            if (_isPickingImage) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
              const SizedBox(height: 6),
              Text(
                l10n?.imageOpening ?? 'Opening...',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary(context)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedImage(Uint8List bytes) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      key: const ValueKey('selected-image'),
      alignment: Alignment.topRight,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 180, maxHeight: 300),
            width: double.infinity,
            color: AppTheme.surfaceTint(context),
            child: Image.memory(bytes, fit: BoxFit.contain),
          ),
        ),
        if (widget.onClear != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: IconButton.filledTonal(
              tooltip: l10n?.imageRemove ?? 'Remove',
              onPressed: _isPickingImage ? null : widget.onClear,
              icon: const Icon(Icons.close),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context);
    final isDark = AppTheme.isDark(context);
    return Container(
      key: const ValueKey('empty-image-picker'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppTheme.darkSurface, AppTheme.darkTintSurface]
              : const [Color(0xFFF0F8F0), AppTheme.accentLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.accentLeaf.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            size: 46,
            color: AppTheme.accentOnSurface(context),
          ),
          const SizedBox(height: 8),
          Text(
            l10n?.imageAddPrompt ?? 'Add Leaf Image',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppTheme.accentOnSurface(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n?.imagePhotoInstructions ?? 'Take or upload a clear photo of the affected plant leaf for diagnostic inference',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary(context),
            ),
          ),
        ],
      ),
    );
  }
}
