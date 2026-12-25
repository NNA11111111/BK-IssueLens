import 'package:url_launcher/url_launcher.dart';

import '../../common/constants/constants.dart';

class UrlLauncherUtils {
  static void launchEmail({
    String email = 'binh01t2@gmail.com',
    String subject = 'Feedback for ${AppConstants.nameApp}  App',
  }) {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: email,
      query: _encodeQueryParameters(<String, String>{'subject': subject}),
    );
    launchUrl(emailLaunchUri);
  }

  static void launchUrlString(String url) {
    launchUrl(Uri.parse(url));
  }

  static void launchPrivacyPolicy() {
    launchUrlString(
      'https://freeaiutilities.mcanswers.ai/skinsort/privacy-policy',
    );
  }

  static void launchTermsOfService() {
    launchUrlString(
      'https://freeaiutilities.mcanswers.ai/skinsort/terms-of-use',
    );
  }

  static void launchSupportEmail() {
    launchEmail(subject: 'Support Request for ${AppConstants.nameApp} App');
  }

  static void launchFeedbackEmail() {
    launchEmail(subject: 'Feedback for ${AppConstants.nameApp} App');
  }

  static String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (MapEntry<String, String> e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }
}
