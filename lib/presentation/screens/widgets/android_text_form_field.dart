import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/res/res.dart';

/// Android-specific TextFormField wrapper that ensures consistent rendering
/// across app lifecycle changes (close/reopen)
class AndroidTextFormField extends StatefulWidget {
  const AndroidTextFormField({
    super.key,
    this.onSuffixTap,
    this.maxLines = 1,
    this.readOnly = false,
    this.isObscure = false,
    this.onEditingComplete,
    this.labelText,
    this.textEditingController,
    this.textInputType,
    this.focusNode,
    this.validator,
    this.showUnderlineBorder = false,
    this.labelWidget,
    this.hintText,
    this.errorText,
    this.showLabelText = true,
    this.maxLength,
    this.showSuffixIcon = false,
    this.suffixWidget,
    this.onChanged,
    this.prefix,
    this.fillColor,
    this.outlineRadius,
    this.onTap,
    this.showBorder = true,
    this.inputFormatters,
    this.autofocus = false,
    this.color,
    this.borderRadius,
    this.onFieldSubmitted,
    this.initialValue,
    this.textCapitalization,
    this.minLines,
    this.hintTextStyle,
    this.height,
    this.borderColor,
    this.style,
  });

  final void Function(String)? onFieldSubmitted;
  final String? labelText;
  final String? errorText;
  final TextEditingController? textEditingController;
  final TextInputType? textInputType;
  final FocusNode? focusNode;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;
  final VoidCallback? onSuffixTap;
  final VoidCallback? onEditingComplete;
  final bool isObscure;
  final String? hintText;
  final int? maxLines;
  final bool readOnly;
  final bool showUnderlineBorder;
  final bool showLabelText;
  final int? maxLength;
  final Widget? labelWidget;
  final bool showSuffixIcon;
  final Widget? suffixWidget;
  final Widget? prefix;
  final Color? fillColor;
  final double? outlineRadius;
  final void Function()? onTap;
  final bool showBorder;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;
  final Color? color;
  final double? borderRadius;
  final String? initialValue;
  final TextCapitalization? textCapitalization;
  final int? minLines;
  final TextStyle? hintTextStyle;
  final double? height;
  final Color? borderColor;
  final TextStyle? style;

  @override
  State<AndroidTextFormField> createState() => _AndroidTextFormFieldState();
}

class _AndroidTextFormFieldState extends State<AndroidTextFormField>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  OutlineInputBorder _outlineInputBorder({
    required Color color,
    double gapPadding = 4.0,
  }) => OutlineInputBorder(
    gapPadding: gapPadding,
    borderSide: BorderSide(width: Dimens.pointSeven, color: color),
    borderRadius: BorderRadius.circular(Dimens.twelve),
  );

  UnderlineInputBorder _underlineInputBorder({required Color color}) =>
      UnderlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.twelve),
        borderSide: BorderSide(width: Dimens.one, color: color),
      );

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    return RepaintBoundary(
      child: Container(
        key: ValueKey('android_textfield_${widget.hintText ?? 'default'}'),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: widget.borderRadius == null
              ? BorderRadius.circular(Dimens.twelve)
              : BorderRadius.circular(widget.borderRadius!),
          border: widget.borderColor != null
              ? Border.all(color: widget.borderColor!)
              : null,
        ),
        child: SizedBox(
          height: widget.height,
          child: TextFormField(
            key: ValueKey('textformfield_${widget.hintText ?? 'default'}'),
            minLines: widget.minLines,
            autofocus: widget.autofocus,
            onFieldSubmitted: widget.onFieldSubmitted,
            textCapitalization:
                widget.textCapitalization ?? TextCapitalization.none,
            onTap: widget.onTap,
            maxLength: widget.maxLength,
            controller: widget.textEditingController,
            keyboardType: widget.textInputType,
            focusNode: widget.focusNode,
            obscureText: widget.isObscure,
            readOnly: widget.readOnly,
            maxLines: widget.maxLines,
            initialValue: widget.initialValue,
            style:
                widget.style ??
                Styles.blackRegular15.copyWith(
                  decoration: TextDecoration.none,
                  color: AppColors.whiteColor,
                ),
            inputFormatters: widget.inputFormatters,
            maxLengthEnforcement: MaxLengthEnforcement.none,
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: Styles.white14w400.copyWith(
                color: AppColors.whiteColor.withOpacity(0.7),
              ),
              filled: true,
              fillColor: AppColors.white10,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Dimens.twelve),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Dimens.twelve),
                borderSide: BorderSide.none,
              ),
              counter: const SizedBox.shrink(),
              errorText: widget.errorText,
              label: widget.labelWidget,
              errorStyle: Styles.redRegular12.copyWith(
                height: 1.3,
                overflow: TextOverflow.visible,
              ),
              errorMaxLines: 3,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                vertical: widget.height != null
                    ? (widget.height! - 20) / 2
                    : Dimens.fifteen,
                horizontal: Dimens.fifteen,
              ),
              prefixIcon: widget.prefix,
              suffixIcon: widget.showSuffixIcon
                  ? TapHandler(
                      onTap: widget.onSuffixTap,
                      child: widget.suffixWidget ?? const SizedBox(),
                    )
                  : null,
              focusedBorder: widget.showUnderlineBorder
                  ? _underlineInputBorder(color: AppColors.primaryColor)
                  : _outlineInputBorder(color: AppColors.primaryColor),
              errorBorder: widget.showUnderlineBorder
                  ? _underlineInputBorder(color: AppColors.redColor)
                  : _outlineInputBorder(color: AppColors.redColor),
              focusedErrorBorder: widget.showUnderlineBorder
                  ? _underlineInputBorder(color: AppColors.redColor)
                  : _outlineInputBorder(color: AppColors.redColor),
            ),
            validator: widget.validator,
            onChanged: widget.onChanged,
            onEditingComplete: widget.onEditingComplete,
          ),
        ),
      ),
    );
  }
}
