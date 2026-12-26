import 'dart:typed_data';

/// Non-web fallback used during unit/widget tests or desktop runs.
Future<bool> triggerBinaryDownload({
  required Uint8List bytes,
  required String filename,
  String mimeType = 'application/pdf',
}) async {
  return false;
}
