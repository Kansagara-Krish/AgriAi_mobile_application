import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../components/agri_header_back_button.dart';
import '../l10n/app_localizations.dart';

const _mediaChannel = MethodChannel('com.agriai/media');

Future<void> openNotePhoto(BuildContext context, Uint8List bytes) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => NotePhotoViewer(bytes: bytes)),
  );
}

class NotePhotoViewer extends StatefulWidget {
  const NotePhotoViewer({super.key, required this.bytes});
  final Uint8List bytes;

  @override
  State<NotePhotoViewer> createState() => _NotePhotoViewerState();
}

class _NotePhotoViewerState extends State<NotePhotoViewer> {
  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final isPng =
          widget.bytes.length > 8 &&
          widget.bytes[0] == 0x89 &&
          widget.bytes[1] == 0x50 &&
          widget.bytes[2] == 0x4e &&
          widget.bytes[3] == 0x47;
      final extension = isPng ? 'png' : 'jpg';
      await _mediaChannel.invokeMethod<String>('saveImageToGallery', {
        'bytes': widget.bytes,
        'fileName':
            'AgriAI_note_${DateTime.now().millisecondsSinceEpoch}.$extension',
        'mimeType': isPng ? 'image/png' : 'image/jpeg',
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.notesPhotoSaved),
          ),
        );
      }
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.notesPhotoSaveFailed),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(l10n.notesPhotoTitle),
        actions: [
          IconButton(
            tooltip: l10n.notesPhotoDownload,
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_rounded),
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 5,
          child: Image.memory(widget.bytes, fit: BoxFit.contain),
        ),
      ),
    );
  }
}
