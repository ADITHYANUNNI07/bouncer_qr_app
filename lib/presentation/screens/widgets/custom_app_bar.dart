import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    this.statusBarColor,
    this.statusBarIconBrightness = Brightness.light,
    this.statusBarBrightness = Brightness.dark,
    this.navigationBarColor = AppColors.whiteColor,
    this.navigationBarIconBrightness = Brightness.dark,
    this.backgroundColor = AppColors.blackColor,
    this.height,
    this.titleWidget,
    this.titleColor,
    this.titleStyle,
    this.actions,
    this.onTap,
    this.iconColor,
    this.isCrossIcon = false,
    this.showIcon = true,
    this.leading,
    this.leadingWidth,
    this.titleSpacing,
    this.centerTitle = true,
    this.isIosBackIcon = false,
    this.bottomWidget,
    this.titleText,
    this.customStyle = false,
  });

  final Color? statusBarColor;
  final Brightness statusBarIconBrightness;
  final Brightness statusBarBrightness;
  final Color navigationBarColor;
  final Brightness navigationBarIconBrightness;
  final Color backgroundColor;
  final double? height;
  final Widget? titleWidget;
  final Color? titleColor;
  final List<Widget>? actions;
  final TextStyle? titleStyle;
  final Color? iconColor;
  final void Function()? onTap;
  final bool isCrossIcon;
  final Widget? leading;
  final bool showIcon;
  final double? leadingWidth;
  final double? titleSpacing;
  final bool centerTitle;
  final bool isIosBackIcon;
  final PreferredSizeWidget? bottomWidget;
  final String? titleText;
  final bool customStyle;

  @override
  Size get preferredSize =>
      Size(Dimens.percentWidth(1), height ?? Dimens.fourtyNine);

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: statusBarColor ?? Colors.transparent,
        statusBarIconBrightness: statusBarIconBrightness,
        statusBarBrightness: statusBarBrightness,
        systemNavigationBarColor: navigationBarColor,
        systemNavigationBarIconBrightness: navigationBarIconBrightness,
      ),
    );

    return AppBar(
      bottom: bottomWidget,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: backgroundColor,
      leadingWidth: leadingWidth,
      titleSpacing: titleSpacing,
      toolbarHeight: height,
      titleTextStyle: customStyle ? titleStyle : Styles.black18w600,
      leading:
          leading ??
          (showIcon
              ? TapHandler(
                  onTap: onTap ?? context.pop,
                  child: UnconstrainedBox(
                    child: AppImage.svg(
                      isCrossIcon
                          ? AssetConstants.back
                          : !isIosBackIcon
                          ? AssetConstants.back
                          : AssetConstants.back,
                      color: iconColor ?? titleColor ?? AppColors.whiteColor,
                    ),
                  ),
                )
              : null),
      automaticallyImplyLeading: false,
      centerTitle: centerTitle,
      title:
          titleWidget ?? Text(titleText ?? '', style: Styles.whiteSemiBold18),
      actions: actions,
    );
  }
}
