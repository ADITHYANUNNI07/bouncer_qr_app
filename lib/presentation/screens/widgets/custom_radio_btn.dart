import 'package:flutter/material.dart';
import 'package:bouncer_qr_app/res/res.dart';

class CustomRadio extends StatelessWidget {
  const CustomRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    required this.size,
    required this.innerSize,
    this.activeColor,
    this.inactiveColor,
  });

  final String value;
  final String? groupValue;
  final Function(String?) onChanged;
  final double size;
  final double innerSize;
  final Color? activeColor;
  final Color? inactiveColor;

  @override
  Widget build(BuildContext context) {
    final isSelected = value == groupValue;

    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        width: size,
        height: size,
        padding: Dimens.edgeInsetsSymmetric(horizontal: Dimens.two),
        decoration: BoxDecoration(
          shape: BoxShape.circle,

          border: Border.all(
            color: isSelected
                ? (activeColor ?? AppColors.primaryColor)
                : (inactiveColor ?? AppColors.color57585A),
            width: 0.8,
          ),
        ),
        child: isSelected
            ? Center(
                child: Container(
                  width: innerSize,
                  height: innerSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: activeColor ?? AppColors.primaryColor,
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
