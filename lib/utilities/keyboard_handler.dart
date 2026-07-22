import 'package:flutter/material.dart';

/// Utility class for handling keyboard-related operations
class KeyboardHandler {
  /// Hides the keyboard by unfocusing the current focus node
  static void hideKeyboard(BuildContext context) {
    FocusScope.of(context).unfocus();
  }

  /// Shows the keyboard by focusing on a specific focus node
  static void showKeyboard(BuildContext context, FocusNode focusNode) {
    FocusScope.of(context).requestFocus(focusNode);
  }

  /// Checks if the keyboard is currently visible
  static bool isKeyboardVisible(BuildContext context) {
    return MediaQuery.of(context).viewInsets.bottom > 0;
  }

  /// Gets the keyboard height
  static double getKeyboardHeight(BuildContext context) {
    return MediaQuery.of(context).viewInsets.bottom;
  }

  /// Gets the available screen height excluding keyboard
  static double getAvailableHeight(BuildContext context) {
    return MediaQuery.of(context).size.height - getKeyboardHeight(context);
  }
}

/// A wrapper widget that provides consistent keyboard handling
class KeyboardAwareWidget extends StatelessWidget {
  const KeyboardAwareWidget({
    super.key,
    required this.child,
    this.padding,
    this.physics,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: physics ?? const BouncingScrollPhysics(),
      child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
    );
  }
}

/// A scaffold wrapper that ensures proper keyboard handling
class KeyboardAwareScaffold extends StatelessWidget {
  const KeyboardAwareScaffold({
    super.key,
    required this.body,
    this.backgroundColor,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.resizeToAvoidBottomInset = true,
  });

  final Widget body;
  final Color? backgroundColor;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: SafeArea(child: body),
    );
  }
}

