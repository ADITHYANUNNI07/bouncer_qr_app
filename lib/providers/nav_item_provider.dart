import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bouncer_qr_app/res/navigators/navbar_type.dart';

class NavItemProvider extends ChangeNotifier {
  NavbarType _currentItem = NavbarType.home;
  NavbarType get currentItem => _currentItem;

  final ValueNotifier<bool> isBottomBarVisible = ValueNotifier(true);

  void updateBottomBarVisibility(bool visible) {
    if (isBottomBarVisible.value != visible) {
      isBottomBarVisible.value = visible;
      notifyListeners();
    }
  }

  void onTap(NavbarType type, BuildContext context) {
    _currentItem = type;
    context.go(type.route);
    notifyListeners();
  }
}
