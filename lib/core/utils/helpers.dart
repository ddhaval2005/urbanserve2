import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class Helpers {
  Helpers._();

  static Future<void> makePhoneCall(BuildContext context, String phoneNumber) async {
    if (phoneNumber.isEmpty) {
      showSnackBar(context, 'Provider has no phone number listed!', isError: true);
      return;
    }
    final uri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      if (!await launchUrl(uri)) {
        showSnackBar(context, 'Could not open phone dialer on this device.', isError: true);
      }
    } catch (e) {
      showSnackBar(context, 'Error launching phone app: $e', isError: true);
    }
  }

  static Future<void> openWhatsApp(BuildContext context, String phoneNumber, {String message = ''}) async {
    if (phoneNumber.isEmpty) {
      showSnackBar(context, 'Provider has no phone number listed!', isError: true);
      return;
    }
    final encodedMessage = Uri.encodeComponent(message);
    final uri = Uri.parse('https://wa.me/$phoneNumber?text=$encodedMessage');
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        showSnackBar(context, 'Could not open browser/WhatsApp on this device.', isError: true);
      }
    } catch (e) {
      showSnackBar(context, 'Error launching WhatsApp: $e', isError: true);
    }
  }

  static void showSnackBar(BuildContext context, String message,
      {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static void showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  static void hideLoadingDialog(BuildContext context) {
    Navigator.of(context).pop();
  }
}
