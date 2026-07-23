import 'package:url_launcher/url_launcher.dart';

Future<void> openWhatsApp({
  required String phoneNumber,
  required String message,
}) async {
  final uri = Uri.parse(
    "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}",
  );

  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } else {
    throw Exception("Could not launch WhatsApp");
  }
}
