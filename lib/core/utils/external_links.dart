import 'package:url_launcher/url_launcher.dart';

class TspUrls {
  TspUrls._();

  static const String home = 'https://teenserviceproject.org';
  static const String research = 'https://teenserviceproject.org/research/';
  static const String privacy = 'https://teenserviceproject.org/privacy';
  static const String terms = 'https://teenserviceproject.org/terms';

  static Future<void> openExternal(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.platformDefault);
  }
}
