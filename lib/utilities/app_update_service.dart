import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';
import 'package:url_launcher/url_launcher.dart';

class AppUpdateService {
  static const String _playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.compas.bouncer';
  static const String _appStoreUrl =
      'https://apps.apple.com/in/app/compas-now/id6749239119';

  // API endpoints for version checking (you can create your own backend API)
  static const String _versionCheckUrl =
      'https://your-backend-api.com/app-version';

  static Future<void> checkForUpdate(BuildContext context) async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      // Get latest version from your backend API
      final latestVersion = await _getLatestVersion();

      if (latestVersion != null) {
        final shouldUpdate = _compareVersions(
          currentVersion,
          latestVersion['version'],
        );

        if (shouldUpdate) {
          _showUpdateDialog(context, latestVersion);
        }
      }
    } catch (e) {
      AppLog.error('Error checking for app update: $e');
    }
  }

  static Future<Map<String, dynamic>?> _getLatestVersion() async {
    try {
      final response = await http.get(Uri.parse(_versionCheckUrl));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'version': data['version'],
          'buildNumber': data['buildNumber'],
          'isForceUpdate': data['isForceUpdate'] ?? false,
          'updateMessage':
              data['updateMessage'] ?? 'A new version is available',
        };
      }
    } catch (e) {
      AppLog.error('Error fetching latest version: $e');
    }

    // Fallback: Return a hardcoded version for testing
    return {
      'version': '1.0.6',
      'buildNumber': '7',
      'isForceUpdate': false,
      'updateMessage':
          'A new version of COMPAS NOW is available with bug fixes and improvements.',
    };
  }

  static bool _compareVersions(String currentVersion, String latestVersion) {
    final current = currentVersion.split('.').map(int.parse).toList();
    final latest = latestVersion.split('.').map(int.parse).toList();

    for (var i = 0; i < 3; i++) {
      final currentPart = i < current.length ? current[i] : 0;
      final latestPart = i < latest.length ? latest[i] : 0;

      if (latestPart > currentPart) return true;
      if (latestPart < currentPart) return false;
    }

    return false;
  }

  static void _showUpdateDialog(
    BuildContext context,
    Map<String, dynamic> updateInfo,
  ) {
    final isForceUpdate = updateInfo['isForceUpdate'] ?? false;

    showDialog(
      context: context,
      barrierDismissible: !isForceUpdate,
      builder: (context) => WillPopScope(
        onWillPop: () async => !isForceUpdate,
        child: AlertDialog(
          backgroundColor: AppColors.blackColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimens.sixteen),
          ),
          title: Row(
            children: [
              Icon(
                Icons.system_update,
                color: AppColors.primaryColor,
                size: Dimens.twentyFour,
              ),
              Dimens.boxWidth12,
              Text(
                'App Update Available',
                style: Styles.white16w600.copyWith(
                  fontFamily: Styles.fontFamilyNewake,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Version ${updateInfo['version']}',
                style: Styles.white14w400.copyWith(
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Dimens.boxHeight8,
              Text(
                updateInfo['updateMessage'],
                style: Styles.white14w400.copyWith(
                  color: AppColors.colorC5C5C6,
                ),
              ),
            ],
          ),
          actions: [
            if (!isForceUpdate) ...[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Later',
                  style: Styles.white14w400.copyWith(
                    color: AppColors.colorC5C5C6,
                  ),
                ),
              ),
            ],
            ElevatedButton(
              onPressed: () => _openStore(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Dimens.eight),
                ),
              ),
              child: Text(
                'Update Now',
                style: Styles.white14w400.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _openStore() async {
    final url = Platform.isAndroid ? _playStoreUrl : _appStoreUrl;

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      AppLog.error('Could not launch store URL: $url');
    }
  }
}
