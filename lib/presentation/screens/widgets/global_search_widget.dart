// import 'package:flutter/material.dart';
// import 'package:bouncer_qr_app/presentation/presentation.dart';
// import 'package:bouncer_qr_app/res/res.dart';
// import 'package:bouncer_qr_app/utilities/utilities.dart';

// class GlobalSearchWidget extends StatelessWidget {
//   GlobalSearchWidget({
//     super.key,
//     this.suffixWidget,
//     this.isReadOnly,
//     this.onTap,
//     this.onChanged,
//     this.formFillColor,
//     this.hintText,
//     this.searchController,
//     this.autofocus = false,
//     this.height,
//     this.prefix,
//     this.width,
//     this.focusNode,
//     this.hintStyle,
//     this.iconColor,
//   });

//   final Widget? suffixWidget;

//   final bool? isReadOnly;
//   final VoidCallback? onTap;

//   final Function(String)? onChanged;
//   final Color? formFillColor;
//   final String? hintText;
//   final bool autofocus;
//   final double? height;
//   final TextEditingController? searchController;
//   final Widget? prefix;
//   final double? width;
//   final FocusNode? focusNode;
//   final TextStyle? hintStyle;
//   final Color? iconColor;

//   @override
//   Widget build(BuildContext context) => Container(
//     decoration: BoxDecoration(
//       color: formFillColor ?? AppColors.whiteColor,
//       borderRadius: BorderRadius.circular(Dimens.eight),
//     ),
//     child: CustomTextFormField(
//       focusNode: focusNode,
//       height: height,
//       autofocus: autofocus,
//       showBorder: false,
//       onChanged: onChanged,
//       onTap: onTap,
//       readOnly: isReadOnly ?? true,
//       textEditingController: searchController,
//       outlineRadius: Dimens.eight,
//       hintText: hintText ?? TranslatedStrings.searchItems,
//       suffixWidget: suffixWidget,
//       showSuffixIcon: suffixWidget != null,
//       hintTextStyle: hintStyle,
//       prefix:
//           prefix ??
//           Padding(
//             padding: Dimens.edgeInsetsSymmetric(
//               horizontal: Dimens.four,
//               vertical: Dimens.nine,
//             ),
//             child: AppImage.svg(
//               AssetConstants.apple,
//               color: iconColor ?? AppColors.borderGreyColor,
//             ),
//           ),
//     ),
//   );
// }
