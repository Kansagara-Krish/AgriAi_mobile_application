import 'dart:io';
import 'dart:typed_data';

import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

Future<String> saveAndOpenPdf({
  required Uint8List bytes,
  required String fileName,
}) async {
  final safeName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  File? savedFile;

  if (Platform.isAndroid) {
    final publicDownloads = Directory('/storage/emulated/0/Download');
    if (await publicDownloads.exists()) {
      try {
        final candidate = File('${publicDownloads.path}/$safeName');
        await candidate.writeAsBytes(bytes, flush: true);
        savedFile = candidate;
      } catch (_) {
        // Scoped storage on newer Android may restrict direct /Download writes;
        // fall back to app-specific external/documents directory below.
      }
    }
  }

  if (savedFile == null) {
    final dir = await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    final candidate = File('${dir.path}/$safeName');
    await candidate.writeAsBytes(bytes, flush: true);
    savedFile = candidate;
  }

  await OpenFilex.open(savedFile.path);
  return savedFile.path;
}
