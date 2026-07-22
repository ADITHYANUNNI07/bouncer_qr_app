import 'package:flutter/material.dart';
import 'package:bouncer_qr_app/res/res.dart';

class CustomChip extends StatelessWidget {
  const CustomChip({
    Key? key,
    required this.label,
    this.categoryName,
    required this.onDeleted,
  }) : super(key: key);

  final String label;
  final String? categoryName;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) => Chip(
    label: Text(
      label,
      style: Styles.blackMedium12.copyWith(fontSize: Dimens.ten),
    ),
    deleteIcon: const Icon(Icons.close, size: 18),
    onDeleted: onDeleted,
    backgroundColor: AppColors.whiteColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: AppColors.colorDBDBDB),
    ),
  );
}
