import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();

    return Scaffold(
      backgroundColor: AppColors.blackColor,
      appBar: AppBar(
        backgroundColor: AppColors.blackColor,
        title: Text('Scan History', style: Styles.white18w400),
      ),
      body:
          eventProvider.events.where((event) => event.allAges == true).length ==
              0
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const AppImage.svg(
                    AssetConstants.recent,
                    height: 100,
                    width: 100,
                    color: AppColors.colorC5C5C6,
                  ),
                  Dimens.boxHeight24,
                  Text(
                    'No scan history yet',
                    style: Styles.white16w400.copyWith(
                      color: AppColors.colorC5C5C6,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: Dimens.edgeInsets16,
              itemCount: eventProvider.events
                  .where((event) => event.allAges == true)
                  .length,
              itemBuilder: (context, index) => Container(
                margin: EdgeInsets.only(bottom: Dimens.sixteen),
                padding: Dimens.edgeInsets16,
                decoration: BoxDecoration(
                  color: AppColors.white10,
                  borderRadius: BorderRadius.circular(Dimens.twelve),
                  border: Border.all(
                    color: AppColors.whiteColor.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Scan #${index + 1}', style: Styles.white16w400),
                    Dimens.boxHeight8,
                    Text(
                      'Scanned at: ${DateTime.now().subtract(Duration(days: index)).toString()}',
                      style: Styles.white14w400.copyWith(
                        color: AppColors.colorC5C5C6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
