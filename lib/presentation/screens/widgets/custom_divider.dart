import 'package:bouncer_qr_app/res/res.dart';
import 'package:flutter/material.dart';
import 'package:bouncer_qr_app/res/theme/dimens.dart';

class CustomDivider extends StatelessWidget {
  const CustomDivider({
    super.key,
    this.thickness,
    this.height,
    this.indent,
    this.endIndent,
    this.color,
  });

  final double? thickness;
  final double? height;
  final double? indent;
  final double? endIndent;
  final Color? color;
  @override
  Widget build(BuildContext context) => Divider(
    height: height ?? Dimens.five + (thickness ?? Dimens.one),
    color: color ?? AppColors.color242424,
    thickness: thickness ?? Dimens.one,
    indent: endIndent ?? Dimens.zero,
    endIndent: endIndent ?? Dimens.zero,
  );
}
