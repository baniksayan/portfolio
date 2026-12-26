import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Web implementation that turns bundled PDF bytes into a Blob URL and
/// triggers a genuine browser download — works under any GitHub Pages base-href.
Future<bool> triggerBinaryDownload({
  required Uint8List bytes,
  required String filename,
  String mimeType = 'application/pdf',
}) async {
  final web.BlobPart part = bytes.toJS;
  final web.Blob blob = web.Blob(
    <web.BlobPart>[part].toJS,
    web.BlobPropertyBag(type: mimeType),
  );
  final String objectUrl = web.URL.createObjectURL(blob);

  final web.HTMLAnchorElement anchor =
      web.document.createElement('a') as web.HTMLAnchorElement;
  anchor.href = objectUrl;
  anchor.download = filename;
  anchor.style.display = 'none';

  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();

  // Delay revoking so Safari/Firefox finish starting the download stream.
  Future<void>.delayed(const Duration(seconds: 2), () {
    web.URL.revokeObjectURL(objectUrl);
  });
  return true;
}
