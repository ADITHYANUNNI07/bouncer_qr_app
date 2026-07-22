import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

Future<void> _refreshStats(BuildContext context) async {
  final eventProvider = Provider.of<EventProvider>(context, listen: false);
  await eventProvider.fetchBouncerEventStats(
    forceRefresh: true,
    context: context,
  );
  if (context.mounted) {
    Utility.showToastMessage('Stats refreshed successfully!');
  }
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshStats(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();

    return Scaffold(
      backgroundColor: AppColors.blackColor,
      appBar: AppBar(
        backgroundColor: AppColors.blackColor,
        title: Text('Dashboard', style: Styles.white18w400),
        actions: [
          IconButton(
            onPressed: () => _refreshStats(context),
            icon: Icon(
              Icons.refresh,
              color: AppColors.primaryColor,
              size: Dimens.twentyFour,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: Dimens.edgeInsets16,
          child: Column(
            children: [
              _buildEventStatsCard(eventProvider),
              Dimens.boxHeight32,
              CustomElevatedBtn(
                height: Dimens.fifty,
                width: double.infinity,
                onTap: () => context.push(RoutesPath.scannerScreen),
                child: Text(
                  'Start Scanning',
                  style: Styles.white16w400.copyWith(
                    color: AppColors.blackColor,
                  ),
                ),
              ),
              Dimens.boxHeight16,
              FutureBuilder<bool>(
                future: SessionManager.instance
                    .getCreateOfflineBookingsPermission(),
                builder: (context, snapshot) {
                  final hasPermission = snapshot.data ?? false;
                  if (!hasPermission) {
                    return const SizedBox.shrink();
                  }
                  return CustomElevatedBtn(
                    height: Dimens.fifty,
                    width: double.infinity,
                    onTap: () =>
                        context.push(RoutesPath.seatArrangementsScreen),
                    child: Text(
                      'Offline Booking',
                      style: Styles.white16w400.copyWith(
                        color: AppColors.blackColor,
                      ),
                    ),
                  );
                },
              ),
              // Add some bottom padding for pull-to-refresh
              SizedBox(height: MediaQuery.of(context).size.height * 0.3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventStatsCard(EventProvider eventProvider) {
    // Load initial data if not available
    if (eventProvider.bouncerStats == null &&
        !eventProvider.isLoadingBouncerStats) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          eventProvider.fetchBouncerEventStats(context: context);
        }
      });
    }

    if (eventProvider.isLoadingBouncerStats) {
      return const Card(
        color: AppColors.color1A1A1A,
        child: SizedBox(
          height: 200,
          child: Center(
            child: CupertinoActivityIndicator(color: AppColors.primaryColor),
          ),
        ),
      );
    }

    if (eventProvider.bouncerStats == null) {
      return const SizedBox.shrink();
    }

    final stats = eventProvider.bouncerStats!;
    return Card(
      color: AppColors.color1A1A1A,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimens.sixteen),
      ),
      child: Padding(
        padding: Dimens.edgeInsets16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Header
            Row(
              children: [
                Icon(
                  Icons.event,
                  color: AppColors.primaryColor,
                  size: Dimens.twenty,
                ),
                Dimens.boxWidth8,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stats.eventTitle,
                        style: Styles.white16w600,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        stats.venue,
                        style: Styles.white14w400.copyWith(
                          color: AppColors.colorC5C5C6,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Dimens.eight,
                    vertical: Dimens.four,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(stats.eventStatus),
                    borderRadius: BorderRadius.circular(Dimens.twelve),
                  ),
                  child: Text(
                    stats.eventStatus.toUpperCase(),
                    style: Styles.white14w500.copyWith(
                      color: AppColors.whiteColor,
                    ),
                  ),
                ),
              ],
            ),
            Dimens.boxHeight16,

            // Event Date
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: AppColors.primaryColor,
                  size: Dimens.sixteen,
                ),
                Dimens.boxWidth8,
                Text(
                  DateFormat(
                    'EEEE, MMMM d, y • h:mm a',
                  ).format(stats.eventDate),
                  style: Styles.white14w400,
                ),
              ],
            ),
            Dimens.boxHeight16,

            // Statistics Grid
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Tickets Sold',
                    stats.statistics.totalTicketsSold.toString(),
                    Icons.confirmation_number,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Revenue',
                    '₹${Utility.formatPrice(stats.statistics.totalRevenue.toInt())}',
                    Icons.currency_rupee,
                  ),
                ),
              ],
            ),
            Dimens.boxHeight12,
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Attended',
                    stats.statistics.totalAttended.toString(),
                    Icons.people,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Attendance',
                    '${stats.statistics.attendanceRate}%',
                    Icons.analytics,
                  ),
                ),
              ],
            ),
            Dimens.boxHeight12,

            // Remaining tickets
            Container(
              width: double.infinity,
              padding: Dimens.edgeInsets12,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(Dimens.eight),
                border: Border.all(
                  color: AppColors.primaryColor.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.inventory,
                    color: AppColors.primaryColor,
                    size: Dimens.sixteen,
                  ),
                  Dimens.boxWidth8,
                  Text(
                    'Remaining Tickets: ${stats.statistics.remainingTickets}',
                    style: Styles.white14w500.copyWith(
                      color: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) => Container(
    padding: Dimens.edgeInsets12,
    margin: EdgeInsets.symmetric(horizontal: Dimens.four),
    decoration: BoxDecoration(
      color: AppColors.blackColor.withOpacity(0.5),
      borderRadius: BorderRadius.circular(Dimens.eight),
    ),
    child: Column(
      children: [
        Icon(icon, color: AppColors.primaryColor, size: Dimens.twenty),
        Dimens.boxHeight4,
        Text(
          value,
          style: Styles.white16w600.copyWith(color: AppColors.primaryColor),
        ),
        Text(
          label,
          style: Styles.white14w400.copyWith(color: AppColors.colorC5C5C6),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'upcoming':
        return AppColors.primaryColor;
      case 'live':
        return Colors.green;
      case 'completed':
        return Colors.grey;
      default:
        return AppColors.primaryColor;
    }
  }
}
