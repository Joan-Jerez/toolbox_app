import 'package:url_launcher/url_launcher.dart';

Future<void> openUrl(String url) async {
  final uri = Uri.parse(url);
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

String stripHtml(String html) {
  return html
      .replaceAll(RegExp(r"<[^>]*>"), " ")
      .replaceAll("&amp;", "&")
      .replaceAll("&quot;", "\"")
      .replaceAll("&#039;", "'")
      .replaceAll("&nbsp;", " ")
      .replaceAll(RegExp(r"\s+"), " ")
      .trim();
}