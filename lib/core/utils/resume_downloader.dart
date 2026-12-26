import 'dart:typed_data';

import 'resume_downloader_stub.dart'
    if (dart.library.js_interop) 'resume_downloader_web.dart' as impl;

/// Downloads binary bytes as a named file in web browsers (no-op stub on VM tests).
Future<bool> triggerBinaryDownload({
  required Uint8List bytes,
  required String filename,
  String mimeType = 'application/pdf',
}) {
  return impl.triggerBinaryDownload(
    bytes: bytes,
    filename: filename,
    mimeType: mimeType,
  );
}
