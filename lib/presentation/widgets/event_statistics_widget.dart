import 'package:flutter/material.dart';
import 'package:bouncer_qr_app/data/models/event_model.dart';
import 'package:bouncer_qr_app/data/models/event_statistics_model.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class EventStatisticsWidget extends StatelessWidget {
  final EventStatisticsModel statistics;
  final List<SeatArrangement> seatArrangements;
  const EventStatisticsWidget({
    super.key,
    required this.statistics,
    required this.seatArrangements,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Statistics',
        style: Styles.white18w400.copyWith(fontFamily: Styles.fontFamilyNewake),
      ),
      Dimens.boxHeight16,
      _buildOverallStats(),
      Dimens.boxHeight24,
      Text('Ticket Sales Breakdown', style: Styles.white16w400),
      Dimens.boxHeight16,

      SeatingArrangementGridView(
        crossAxisCount: 1,
        childAspectRatio: 2.4,
        seatArrangements: seatArrangements,
        seatArrangementBreakdowns: statistics.seatTypeBreakdown,
      ),
    ],
  );

  Widget _buildOverallStats() => Container(
    padding: Dimens.edgeInsets16,
    decoration: BoxDecoration(
      color: AppColors.white10,
      borderRadius: BorderRadius.circular(Dimens.twelve),
      border: Border.all(color: AppColors.whiteColor.withOpacity(0.3)),
    ),
    child: Column(
      children: [
        Row(
          children: [
            _buildStatItem(
              'Total Revenue',
              '₹${Utility.formatPrice(statistics.totalRevenue)}',
              AppColors.primaryColor,
            ),
            Container(
              height: 40,
              width: 1,
              color: AppColors.whiteColor.withOpacity(0.1),
            ),
            _buildStatItem(
              'Occupancy',
              '${statistics.occupancyRate.toStringAsFixed(1)}%',
              AppColors.primaryColor,
            ),
          ],
        ),
        Divider(color: AppColors.whiteColor.withOpacity(0.1)),
        Row(
          children: [
            _buildStatItem(
              'Tickets Sold',
              '${statistics.totalTicketsSold}/${statistics.totalTicketsAvailable}',
              AppColors.colorC5C5C6,
            ),
            Container(
              height: 40,
              width: 1,
              color: AppColors.whiteColor.withOpacity(0.1),
            ),
            _buildStatItem(
              'Free vs Paid',
              '${statistics.summary.freeTicketsSold}/${statistics.summary.paidTicketsSold}',
              AppColors.colorC5C5C6,
            ),
          ],
        ),
      ],
    ),
  );

  Widget _buildStatItem(String label, String value, Color valueColor) =>
      Expanded(
        child: Column(
          children: [
            Text(
              label,
              style: Styles.white14w400.copyWith(color: AppColors.colorC5C5C6),
            ),
            Dimens.boxHeight8,
            Text(
              value,
              style: Styles.white16w400.copyWith(
                color: valueColor,
                fontFamily: Styles.fontFamilyNewake,
              ),
            ),
          ],
        ),
      );
}
