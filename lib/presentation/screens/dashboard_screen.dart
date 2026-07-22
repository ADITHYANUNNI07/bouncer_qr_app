import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Consumer3<AuthProvider, NavItemProvider, EventProvider>(
        builder: (context, authProvider, navProvider, eventProvider, _) =>
            Scaffold(
              backgroundColor: AppColors.blackColor,
              body: Stack(children: [child]),
              bottomNavigationBar: ValueListenableBuilder<bool>(
                valueListenable: navProvider.isBottomBarVisible,
                builder: (context, isVisible, _) => isVisible
                    ? SafeArea(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.blackColor,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, -5),
                              ),
                            ],
                          ),
                          padding: Dimens.edgeInsets12_16,
                          child: GNav(
                            backgroundColor: AppColors.blackColor,
                            color: AppColors.colorC5C5C6,
                            activeColor: AppColors.primaryColor,
                            tabBackgroundColor: AppColors.blackColor,
                            gap: 8,
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                            selectedIndex: NavbarType.values.indexOf(
                              navProvider.currentItem,
                            ),
                            onTabChange: (index) async {
                              final type = NavbarType.values[index];
                              if ((type == NavbarType.history ||
                                      type == NavbarType.account) &&
                                  !await authProvider.isLoggedIn()) {
                                if (context.mounted) {
                                  await context.push(RoutesPath.loginScreen);
                                }
                                return;
                              }
                              if (context.mounted) {
                                navProvider.onTap(type, context);
                              }
                            },
                            tabs: NavbarType.values.map((e) {
                              final isSelected = navProvider.currentItem == e;
                              return GButton(
                                icon: Icons.circle_outlined,
                                leading: AppImage.svg(
                                  isSelected ? e.filledIcon : e.outlineIcon,
                                  height: Dimens.twentyTwo,
                                  width: Dimens.twentyTwo,
                                  color: isSelected
                                      ? AppColors.primaryColor
                                      : AppColors.colorC5C5C6,
                                ),
                                text: isSelected ? e.label : '',
                                textColor: isSelected
                                    ? AppColors.primaryColor
                                    : AppColors.primaryColor,
                                backgroundColor: isSelected
                                    ? AppColors.white10
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(
                                  Dimens.sixteen,
                                ),
                                iconColor: isSelected
                                    ? AppColors.whiteColor
                                    : AppColors.colorC5C5C6,
                              );
                            }).toList(),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
      );
}
