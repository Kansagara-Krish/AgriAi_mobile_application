import 'dart:typed_data';

Future<String> saveAndOpenPdf({
  required Uint8List bytes,
  required String fileName,
}) async {
  throw UnsupportedError('PDF saving to device storage is supported on mobile.');
}
