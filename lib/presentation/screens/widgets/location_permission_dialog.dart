import 'package:flutter/material.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';
import 'package:bouncer_qr_app/utilities/location_permission_handler.dart';

class LocationPermissionDialog extends StatelessWidget {
  const LocationPermissionDialog({super.key});

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppColors.blackColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Dimens.sixteen),
    ),
    title: Text(
      'Location Permission',
      style: Styles.white18w400.copyWith(fontWeight: FontWeight.bold),
    ),
    content: Text(
      'This app needs location access to provide you with relevant services and features. Please allow location access to continue.',
      style: Styles.white14w400.copyWith(color: AppColors.colorC5C5C6),
    ),
    actions: [
      TextButton(
        onPressed: () {
          Navigator.of(context).pop(false);
        },
        child: Text(
          'Not Now',
          style: Styles.white14w400.copyWith(color: AppColors.colorC5C5C6),
        ),
      ),
      ElevatedButton(
        onPressed: () async {
          Navigator.of(context).pop(true);
          await LocationPermissionHandler.handleLocationPermission(context);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimens.eight),
          ),
        ),
        child: Text('Allow', style: Styles.white14w500),
      ),
    ],
  );
}
