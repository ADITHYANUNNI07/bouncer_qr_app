// import 'dart:convert';

// import 'package:flutter/services.dart';
// import 'package:bouncer_qr_app/domain/domain.dart';

// extension emptyExtension on String? {
//   bool get isEmptyOrNull {
//     final finalString = this?.trim();
//     return finalString == null ||
//         finalString == ' ' ||
//         finalString.isEmpty == true;
//   }
// }

// extension emptyListExtension on List<dynamic>? {
//   bool get isEmptyOrNull => this == null || this?.isEmpty == true;
// }

// extension zeroOrNullExtension on double? {
//   bool get isZeroOrNull => this == null || this == 0;
// }

// extension StringExtension on String {
//   String capitalize() =>
//       length > 1
//           ? '${this[0].toUpperCase()}${substring(1).toLowerCase()}'
//           : toUpperCase();
// }

// extension errorMessageExtension on ApiResult<ResponseClass?> {
//   String? getErrorMessage() {
//     try {
//       final jsonString = data?.data;
//       if (jsonString == null || jsonString.isEmpty) return null;
//       final decoded = jsonDecode(jsonString);
//       return decoded['message'] as String?;
//     } catch (e) {
//       return null;
//     }
//   }
// }

// class FirstUpperCaseTextFormatter extends TextInputFormatter {
//   @override
//   TextEditingValue formatEditUpdate(
//     TextEditingValue oldValue,
//     TextEditingValue newValue,
//   ) {
//     if (newValue.text.isNotEmpty) {
//       return newValue.copyWith(
//         text: newValue.text[0].toUpperCase() + newValue.text.substring(1),
//       );
//     } else {
//       return newValue;
//     }
//   }
// }
