import 'dart:io';
import 'package:bouncer_qr_app/utilities/utilities.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Helper class for handling UPI payments and external URL schemes
class UpiHelper {
  /// Check if a UPI app is available on the device
  static Future<bool> isUpiAppAvailable() async {
    if (!Platform.isAndroid) return false;

    // Test with a dummy UPI URL to check if any UPI app can handle it
    const testUpiUrl = 'upi://pay?pa=test@upi&pn=Test&am=1&cu=INR';
    final uri = Uri.parse(testUpiUrl);
    return await canLaunchUrl(uri);
  }

  /// Launch a UPI payment URL
  static Future<bool> launchUpiPayment(
    String upiUrl,
    BuildContext context,
  ) async {
    try {
      final uri = Uri.parse(upiUrl);

      if (await canLaunchUrl(uri)) {
        final result = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );

        if (!result) {
          _showErrorSnackBar(context, 'Unable to open UPI payment');
        }

        return result;
      } else {
        _showErrorSnackBar(context, 'No UPI app found!');
        return false;
      }
    } catch (e) {
      debugPrint('Error launching UPI payment: $e');
      _showErrorSnackBar(context, 'Unable to open UPI payment: $e');
      return false;
    }
  }

  /// Launch any external URL scheme
  static Future<bool> launchExternalUrl(
    String url,
    BuildContext context,
  ) async {
    try {
      final uri = Uri.parse(url);

      if (await canLaunchUrl(uri)) {
        final result = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );

        if (!result) {
          _showErrorSnackBar(context, 'Unable to open URL');
        }

        return result;
      } else {
        _showErrorSnackBar(context, 'Cannot open this URL');
        return false;
      }
    } catch (e) {
      debugPrint('Error launching external URL: $e');
      _showErrorSnackBar(context, 'Unable to open URL: $e');
      return false;
    }
  }

  /// Check if URL is a UPI payment URL
  static bool isUpiUrl(String url) {
    final lowerUrl = url.toLowerCase();
    return lowerUrl.startsWith('upi://') ||
        lowerUrl.startsWith('tez://') ||
        lowerUrl.startsWith('phonepe://') ||
        lowerUrl.startsWith('paytm://') ||
        lowerUrl.startsWith('gpay://') ||
        lowerUrl.startsWith('bhim://') ||
        lowerUrl.startsWith('kiwi://') ||
        lowerUrl.startsWith('paytmmp://') ||
        lowerUrl.startsWith('credpay://');
  }

  /// Check if URL is an external scheme that should be launched externally
  static bool isExternalScheme(String url) {
    final lowerUrl = url.toLowerCase();
    return lowerUrl.startsWith('tel://') ||
        lowerUrl.startsWith('mailto://') ||
        lowerUrl.startsWith('sms://') ||
        lowerUrl.startsWith('whatsapp://') ||
        lowerUrl.startsWith('telegram://') ||
        lowerUrl.startsWith('upi://') ||
        lowerUrl.startsWith('tez://') ||
        lowerUrl.startsWith('phonepe://') ||
        lowerUrl.startsWith('paytm://') ||
        lowerUrl.startsWith('gpay://') ||
        lowerUrl.startsWith('bhim://') ||
        lowerUrl.startsWith('kiwi://') ||
        lowerUrl.startsWith('paytmmp://') ||
        lowerUrl.startsWith('credpay://');
  }

  /// Show error snackbar
  static void _showErrorSnackBar(BuildContext context, String message) {
    if (context.mounted) {
      Utility.showSnackBar(context: context, message: message);
    }
  }
}
