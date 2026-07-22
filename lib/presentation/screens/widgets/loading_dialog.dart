import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

/// loading dialog widget used for loading dialog throughout the app
class LoadingDialog extends StatelessWidget {
  const LoadingDialog({super.key});

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.color202020.withValues(alpha: 0.6),
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            decoration: const BoxDecoration(shape: BoxShape.circle),
            height: Dimens.sixty,
            width: Dimens.sixty,
            child: Padding(
              padding: Dimens.edgeInsets0,
              child: Lottie.asset(AssetConstants.compasloading),
            ),
          ),
          // Lottie.asset(
          //   AssetConstants.loadingText,
          //   width: Dimens.hundredFiftySix,
          // ),
        ],
      ),
    ),
  );
}
