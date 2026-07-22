import 'package:flutter/cupertino.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/res/res.dart';

class CustomElevatedBtn extends StatelessWidget {
  const CustomElevatedBtn({
    super.key,
    required this.height,
    required this.width,
    required this.child,
    this.onTap,
    this.isEnabled = true,
    this.isLoading = false,
  });
  final double height;
  final double width;
  final Widget child;
  final VoidCallback? onTap;
  final bool isEnabled;
  final bool isLoading;
  @override
  Widget build(BuildContext context) => TapHandler(
    onTap: isEnabled ? onTap : null,
    child: Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: isEnabled
            ? null
            : AppColors.greyColor.withAlpha((0.5 * 255).toInt()),
        gradient: isEnabled
            ? const LinearGradient(
                colors: [AppColors.secondaryColor, AppColors.primaryColor],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              )
            : null,
        borderRadius: BorderRadius.circular(Dimens.twelve),
      ),
      child: Center(
        child: isLoading
            ? const CupertinoActivityIndicator(color: AppColors.whiteColor)
            : child,
      ),
    ),
  );
}
