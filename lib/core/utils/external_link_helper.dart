import 'package:url_launcher/url_launcher.dart';

/// Launches external HTTP, mailto, and document URLs safely.
abstract final class ExternalLinkHelper {
  static Future<bool> openUrl(String rawUrl) async {
    final Uri? uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || !uri.hasScheme) return false;
    return launchUrl(uri, mode: LaunchMode.platformDefault, webOnlyWindowName: '_blank');
  }

  static Future<bool> openEmail({
    required String address,
    String? subject,
    String? body,
  }) async {
    final Map<String, String> query = <String, String>{};
    if (subject != null && subject.isNotEmpty) query['subject'] = subject;
    if (body != null && body.isNotEmpty) query['body'] = body;

    final Uri uri = Uri(
      scheme: 'mailto',
      path: address,
      queryParameters: query.isEmpty ? null : query,
    );
    return launchUrl(uri, mode: LaunchMode.platformDefault);
  }
}
