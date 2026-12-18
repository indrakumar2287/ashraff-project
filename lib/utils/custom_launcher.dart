import 'package:shopping_app/utils/custom_toast.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> launcCustomhUrl(String url) async {
  final launched = await launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
  if (!launched) {
    showSnackBar(text: 'Could not open link.', isSuccess: false);
  }
}
