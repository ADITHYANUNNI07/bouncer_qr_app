import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/res/res.dart';

/// Custom button widget
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.height,
    required this.width,
    required this.onTap,
    this.radius,
    required this.color,
    this.borderColor = AppColors.borderGreyColor,
    required this.text,
    required this.textStyle,
    this.svgIcon = '',
    this.pngIcon = '',
    this.blurRadius = 0,
    this.offset = 0,
    this.disabled = false,
    this.disabledColor = AppColors.borderGreyColor,
    this.iconHeight,
    this.iconWidth,
    this.disableTap,
    this.padding,
    this.isLoading = false,
    this.iconColor,
  });

  final double height;
  final double width;
  final double? radius;
  final Color color;
  final VoidCallback? onTap;
  final String text;
  final TextStyle? textStyle;
  final String svgIcon;
  final String pngIcon;
  final Color borderColor;
  final double blurRadius;
  final double offset;
  final bool disabled;
  final Color disabledColor;
  final double? iconHeight;
  final double? iconWidth;
  final void Function()? disableTap;
  final EdgeInsetsGeometry? padding;
  final bool? isLoading;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) => TapHandler.ripple(
    onTap: disabled ? disableTap : onTap,
    child: Container(
      padding: padding,
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: disabled ? disabledColor : color,
        borderRadius: BorderRadius.circular(radius ?? Dimens.twelve),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (svgIcon.isNotEmpty) ...[
            SvgPicture.asset(
              svgIcon,
              width: iconWidth ?? Dimens.twelve,
              height: iconHeight ?? Dimens.twentyFour,
              color: iconColor,
            ),
            Dimens.boxWidth10,
          ],
          if (pngIcon.isNotEmpty) ...[
            Image.asset(
              pngIcon,
              width: iconWidth ?? Dimens.twelve,
              height: iconHeight ?? Dimens.twentyFour,
            ),
            Dimens.boxWidth10,
          ],
          isLoading == true
              ? const CircularProgressIndicator(color: AppColors.whiteColor)
              : Text(
                  text,
                  style: textStyle?.copyWith(
                    color: disabled
                        ? AppColors.lightGreyColor
                        : textStyle?.color,
                  ),
                ),
        ],
      ),
    ),
  );
}
