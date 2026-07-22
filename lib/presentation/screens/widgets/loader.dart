import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:bouncer_qr_app/res/theme/theme_exports.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class AppLoader extends StatelessWidget {
  const AppLoader({super.key, this.isDialog = true, this.message});

  final bool isDialog;
  final String? message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: isDialog && message != null
          ? Dimens.edgeInsets16
          : Dimens.edgeInsets8,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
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
          if (isDialog && message != null) ...[
            Dimens.boxWidth16,
            Text(message!, style: Styles.blackBold14),
          ],
        ],
      ),
    ),
  );
}
