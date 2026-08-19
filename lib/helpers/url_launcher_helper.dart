import 'package:url_launcher/url_launcher.dart';

/// Thin wrapper around `url_launcher` for the common cases so call sites
/// don't repeat the `Uri.parse` + `canLaunchUrl` boilerplate.
class UrlLauncherHelper {
  const UrlLauncherHelper._();

  static Future<bool> openUrl(String url) {
    return _launch(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  static Future<bool> call(String phoneNumber) {
    return _launch(Uri(scheme: 'tel', path: phoneNumber));
  }

  static Future<bool> sms(String phoneNumber) {
    return _launch(Uri(scheme: 'sms', path: phoneNumber));
  }

  static Future<bool> email(String address, {String subject = ''}) {
    return _launch(Uri(
      scheme: 'mailto',
      path: address,
      query: subject.isEmpty ? null : 'subject=${Uri.encodeComponent(subject)}',
    ));
  }

  static Future<bool> _launch(Uri uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
    if (!await canLaunchUrl(uri)) return false;
    return launchUrl(uri, mode: mode);
  }
}
