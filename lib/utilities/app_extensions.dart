import 'package:flutter/material.dart';

extension ContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);

  TextTheme get textTheme => theme.textTheme;

  Size get size => MediaQuery.of(this).size;

  double get height => size.height;

  double get width => size.width;
}

extension removeEmptyElementExtension on Map<String, dynamic> {
  Map<String, dynamic> removeEmptyValues() {
    removeWhere((key, value) => value is List
        ? value.isEmpty
        : (value == null || (value is String && value.isNullOrEmpty)));
    return this;
  }
}

extension NullStringExtension on String? {
  bool get isNullOrEmpty => this == null || this!.isEmpty;

  bool get isValidUrl {
    if (this == null) {
      return false;
    }
    const urlPattern =
        r'^(https?:\/\/)?([a-zA-Z0-9_-]+\.)+[a-zA-Z]{2,}(\/[a-zA-Z0-9._-]+)*\/?$';
    final regex = RegExp(urlPattern);
    return regex.hasMatch(this!);
  }

  String markAsRequired() => '$this *';
}
