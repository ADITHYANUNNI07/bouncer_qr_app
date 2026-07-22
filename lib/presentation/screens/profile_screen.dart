import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final eventProvider = context.watch<EventProvider>();

    return Scaffold(
      backgroundColor: AppColors.blackColor,
      appBar: AppBar(
        backgroundColor: AppColors.blackColor,
        title: Text('Profile', style: Styles.white18w400),
        actions: [
          IconButton(
            onPressed: () async {
              await authProvider.logout();
              if (context.mounted) {
                context.go(RoutesPath.loginScreen);
              }
            },
            icon: AppImage.svg(
              AssetConstants.logout,
              color: AppColors.whiteColor,
              height: Dimens.twentyFour,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: Dimens.edgeInsets16,
        children: [
          Container(
            padding: Dimens.edgeInsets16,
            decoration: BoxDecoration(
              color: AppColors.white10,
              borderRadius: BorderRadius.circular(Dimens.twelve),
              border: Border.all(color: AppColors.whiteColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Container(
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    color: AppColors.colorC5C5C6,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: AppImage.svg(
                      AssetConstants.profile,
                      color: AppColors.blackColor,
                      height: Dimens.thirty,
                    ),
                  ),
                ),
                Dimens.boxHeight17,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Admin', style: Styles.white18w400),
                      Dimens.boxHeight8,
                      Text(
                        'admin@example.com',
                        style: Styles.white14w400.copyWith(
                          color: AppColors.colorC5C5C6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Dimens.boxHeight24,
          Text('Statistics', style: Styles.white18w400),
          Dimens.boxHeight17,
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: Dimens.sixteen,
            crossAxisSpacing: Dimens.sixteen,
            childAspectRatio: 1.3,
            children: [
              // _buildStatCard(
              //   'Total Scans',
              //   eventProvider.events.length.toString(),
              //   AssetConstants.ticket,
              // ),
              // _buildStatCard(
              //   'Successful',
              //   eventProvider.events.where((event) => event.isAttended).length.toString(),
              //   AssetConstants.check,
              // ),
              // _buildStatCard(
              //   'Pending',
              //   eventProvider.events.where((event) => !event.isAttended).length.toString(),
              //   AssetConstants.clock,
              // ),
              // _buildStatCard(
              //   'Earnings',
              //   '₹${eventProvider.events.where((event) => event.isAttended).sum((event) => event.price)}',
              //   AssetConstants.bill,
              // ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, String icon) => Container(
    padding: Dimens.edgeInsets16,
    decoration: BoxDecoration(
      color: AppColors.white10,
      borderRadius: BorderRadius.circular(Dimens.twelve),
      border: Border.all(color: AppColors.whiteColor.withOpacity(0.3)),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AppImage.svg(
          icon,
          color: AppColors.whiteColor,
          height: Dimens.twentyFour,
        ),
        Dimens.boxHeight12,
        Text(title, style: Styles.white14w400),
        Dimens.boxHeight8,
        Text(
          value,
          style: Styles.white18w400.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
}
