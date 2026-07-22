import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bouncer_qr_app/data/models/event_model.dart';
import 'package:bouncer_qr_app/data/models/event_statistics_model.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/presentation/widgets/event_statistics_widget.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/timezone_utils.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';
import 'package:url_launcher/url_launcher.dart';

class EventDetailScreen extends StatelessWidget {
  final EventModel event;

  const EventDetailScreen({super.key, required this.event});

  Future<EventStatisticsModel?> _loadStatistics(BuildContext context) async {
    final eventProvider = Provider.of<EventProvider>(context, listen: false);
    return eventProvider.fetchEventStatistics(event.id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.blackColor,
    body: CustomScrollView(
      slivers: [
        // Event Image and Back Button
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          backgroundColor: AppColors.blackColor,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                event.posterImage != null
                    ? Image.network(
                        event.posterImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: AppColors.color1A1A1A,
                          child: const Icon(
                            Icons.event,
                            color: AppColors.color808080,
                            size: 80,
                          ),
                        ),
                      )
                    : Container(
                        color: AppColors.color1A1A1A,
                        child: const Icon(
                          Icons.event,
                          color: AppColors.color808080,
                          size: 80,
                        ),
                      ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        AppColors.blackColor.withOpacity(0.8),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),

        // Event Details
        SliverToBoxAdapter(
          child: Padding(
            padding: Dimens.edgeInsets16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Live Status
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        event.title,
                        style: Styles.white18w400.copyWith(
                          fontSize: Dimens.twentyFour,
                          fontFamily: Styles.fontFamilyNewake,
                        ),
                      ),
                    ),
                    if (event.statistics.isLive)
                      Container(
                        padding: Dimens.edgeInsets8,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          borderRadius: BorderRadius.circular(Dimens.eight),
                        ),
                        child: Text(
                          'LIVE',
                          style: Styles.white14w400.copyWith(
                            color: AppColors.blackColor,
                          ),
                        ),
                      ),
                  ],
                ),
                Dimens.boxHeight16,

                // Venue and Date
                _buildInfoRow(
                  icon: AssetConstants.location,
                  title: event.venue,
                  subtitle: event.address,
                  onTap: () async {
                    final url =
                        'https://www.google.com/maps/search/?api=1&query=${event.latitude},${event.longitude}';
                    if (await canLaunchUrl(Uri.parse(url))) {
                      await launchUrl(Uri.parse(url));
                    }
                  },
                ),
                Dimens.boxHeight12,
                _buildInfoRow(
                  icon: AssetConstants.calendar,
                  title: TimezoneUtils.formatUTCtoIST(
                    event.eventDate,
                    'EEEE, MMMM d, y',
                  ),
                  subtitle:
                      'Duration: ${Duration(milliseconds: event.eventDuration).inHours} hours',
                ),
                Dimens.boxHeight24,

                // Statistics
                FutureBuilder<EventStatisticsModel?>(
                  future: _loadStatistics(context),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return const SizedBox.shrink();
                    }
                    return EventStatisticsWidget(
                      statistics: snapshot.data!,
                      seatArrangements: event.seatArrangements,
                    );
                  },
                ),
                Dimens.boxHeight24,

                // Artists

                // Ticket Categories

                // ListView.builder(
                //   shrinkWrap: true,
                //   physics: const NeverScrollableScrollPhysics(),
                //   itemCount: event.seatArrangements.length,
                //   itemBuilder: (context, index) {
                //     final seat = event.seatArrangements[index];
                //     return Container(
                //       margin: EdgeInsets.only(
                //         bottom: index != event.seatArrangements.length - 1
                //             ? 12
                //             : 0,
                //       ),
                //       padding: Dimens.edgeInsets16,
                //       decoration: BoxDecoration(
                //         color: AppColors.white10,
                //         borderRadius: BorderRadius.circular(Dimens.twelve),
                //         border: Border.all(
                //           color: AppColors.whiteColor.withOpacity(0.3),
                //         ),
                //       ),
                //       child: Row(
                //         children: [
                //           Expanded(
                //             child: Column(
                //               crossAxisAlignment: CrossAxisAlignment.start,
                //               children: [
                //                 Text(seat.category, style: Styles.white16w400),
                //                 if (seat.isRedeemable) ...[
                //                   Dimens.boxHeight4,
                //                   Text(
                //                     'Redeemable: ₹${seat.redeemableAmount.toStringAsFixed(0)}',
                //                     style: Styles.white14w400.copyWith(
                //                       color: AppColors.colorC5C5C6,
                //                     ),
                //                   ),
                //                 ],
                //               ],
                //             ),
                //           ),
                //           Text(
                //             seat.isFree
                //                 ? 'FREE'
                //                 : '₹${seat.price.toStringAsFixed(0)}',
                //             style: Styles.white16w400.copyWith(
                //               color: AppColors.primaryColor,
                //               fontFamily: Styles.fontFamilyNewake,
                //             ),
                //           ),
                //         ],
                //       ),
                //     );
                //   },
                // ),
                Dimens.boxHeight24,
                if (event.artists.isNotEmpty) ...[
                  Text(
                    'Artists',
                    style: Styles.white18w400.copyWith(
                      fontFamily: Styles.fontFamilyNewake,
                    ),
                  ),
                  Dimens.boxHeight16,
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: event.artists.length,
                      itemBuilder: (context, index) {
                        final artist = event.artists[index];
                        return Container(
                          width: 100,
                          margin: EdgeInsets.only(
                            right: index != event.artists.length - 1
                                ? Dimens.sixteen
                                : 0,
                          ),
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 40,
                                backgroundColor: AppColors.white10,
                                backgroundImage: artist.imagesUrl.isNotEmpty
                                    ? NetworkImage(artist.imagesUrl.first)
                                    : null,
                                child: artist.imagesUrl.isEmpty
                                    ? const Icon(
                                        Icons.person,
                                        size: 40,
                                        color: AppColors.colorC5C5C6,
                                      )
                                    : null,
                              ),
                              Dimens.boxHeight8,
                              Text(
                                artist.name,
                                style: Styles.white14w400,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Dimens.boxHeight24,
                ],

                // Additional Information
                Text(
                  'Additional Information',
                  style: Styles.white18w400.copyWith(
                    fontFamily: Styles.fontFamilyNewake,
                  ),
                ),
                Dimens.boxHeight16,
                _buildInfoGrid(),
                Dimens.boxHeight24,

                // Terms and Conditions
                Text(
                  'Terms & Conditions',
                  style: Styles.white18w400.copyWith(
                    fontFamily: Styles.fontFamilyNewake,
                  ),
                ),
                Dimens.boxHeight8,
                Text(
                  event.termsAndConditions,
                  style: Styles.white14w400.copyWith(
                    color: AppColors.colorC5C5C6,
                  ),
                ),
                Dimens.boxHeight32,
              ],
            ),
          ),
        ),
      ],
    ),
    bottomNavigationBar: Container(
      padding: Dimens.edgeInsets16,
      decoration: BoxDecoration(
        color: AppColors.blackColor,
        border: Border(
          top: BorderSide(color: AppColors.whiteColor.withOpacity(0.1)),
        ),
      ),
      child: CustomElevatedBtn(
        height: Dimens.fifty,
        width: double.infinity,
        onTap: () {
          // TODO: Implement booking
        },
        child: Text(
          'Book Now',
          style: Styles.white16w400.copyWith(
            color: AppColors.blackColor,
            fontFamily: Styles.fontFamilyNewake,
          ),
        ),
      ),
    ),
  );

  Widget _buildInfoRow({
    required String icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) => InkWell(
    onTap: onTap,
    child: Row(
      children: [
        AppImage.svg(
          icon,
          color: AppColors.primaryColor,
          height: Dimens.twenty,
        ),
        Dimens.boxWidth12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Styles.white16w400),
              Text(
                subtitle,
                style: Styles.white14w400.copyWith(
                  color: AppColors.colorC5C5C6,
                ),
              ),
            ],
          ),
        ),
        if (onTap != null)
          AppImage.svg(
            AssetConstants.rightBracket,
            color: AppColors.colorC5C5C6,
            height: Dimens.sixteen,
          ),
      ],
    ),
  );

  Widget _buildInfoGrid() {
    final items = [
      if (event.languages.isNotEmpty)
        _InfoItem(
          icon: Icons.language,
          title: 'Languages',
          value: event.languages.join(', '),
        ),
      if (event.eventTypes.isNotEmpty)
        _InfoItem(
          icon: Icons.category,
          title: 'Event Type',
          value: event.eventTypes.join(', '),
        ),
      if (event.entryAllowedFor.isNotEmpty)
        _InfoItem(
          icon: Icons.person,
          title: 'Entry For',
          value: event.entryAllowedFor.join(', '),
        ),
      _InfoItem(
        icon: Icons.child_care,
        title: 'Safe for Kids',
        value: event.safeForKids ? 'Yes' : 'No',
      ),
      _InfoItem(
        icon: Icons.pets,
        title: 'Pet Friendly',
        value: event.safeForPets ? 'Yes' : 'No',
      ),
      _InfoItem(
        icon: Icons.accessible,
        title: 'Wheelchair Access',
        value: event.wheelchairAccessible ? 'Yes' : 'No',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2,
        crossAxisSpacing: Dimens.sixteen,
        mainAxisSpacing: Dimens.sixteen,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          padding: Dimens.edgeInsets12,
          decoration: BoxDecoration(
            color: AppColors.white10,
            borderRadius: BorderRadius.circular(Dimens.twelve),
            border: Border.all(color: AppColors.whiteColor.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    item.icon,
                    color: AppColors.primaryColor,
                    size: Dimens.sixteen,
                  ),
                  Dimens.boxWidth8,
                  Text(item.title, style: Styles.white14w400),
                ],
              ),
              Dimens.boxHeight4,
              Text(
                item.value,
                style: Styles.white14w400.copyWith(
                  color: AppColors.colorC5C5C6,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String title;
  final String value;

  _InfoItem({required this.icon, required this.title, required this.value});
}

class SeatingArrangementGridView extends StatelessWidget {
  const SeatingArrangementGridView({
    super.key,
    required this.crossAxisCount,
    required this.childAspectRatio,
    required this.seatArrangements,
    required this.seatArrangementBreakdowns,
  });

  final int crossAxisCount;
  final double childAspectRatio;
  final List<SeatTypeBreakdown> seatArrangementBreakdowns;
  final List<SeatArrangement> seatArrangements;

  @override
  Widget build(BuildContext context) => GridView.builder(
    physics: const NeverScrollableScrollPhysics(),
    shrinkWrap: true,
    itemCount: seatArrangements.length,
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: Dimens.sixteen,
      mainAxisSpacing: Dimens.sixteen,
      childAspectRatio: childAspectRatio,
    ),
    itemBuilder: (context, index) => SeatingArrangementCard(
      seatArrangementBreakdown: seatArrangementBreakdowns[index],
      seatArrangement: seatArrangements[index],
    ),
  );
}

class SeatingArrangementCard extends StatelessWidget {
  const SeatingArrangementCard({
    super.key,
    required this.seatArrangementBreakdown,
    required this.seatArrangement,
  });

  final SeatTypeBreakdown seatArrangementBreakdown;
  final SeatArrangement seatArrangement;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Container(
      padding: EdgeInsets.all(Dimens.sixteen),
      decoration: BoxDecoration(
        color: AppColors.color202020,
        borderRadius: BorderRadius.circular(Dimens.twelve),
        border: Border.all(color: AppColors.color242424, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimens.eight,
                  vertical: Dimens.four,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(Dimens.four),
                ),
                child: Text(
                  seatArrangement.category,
                  style: Styles.white14w500.copyWith(
                    fontSize: Dimens.eleven,
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                seatArrangement.price.toInt() == 0
                    ? 'FREE'
                    : '₹${Utility.formatPrice(seatArrangement.price.toInt())}',
                style: Styles.white14w500.copyWith(
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.normal,
                  fontFamily: Styles.fontFamilyNewake,
                ),
              ),
            ],
          ),
          Dimens.boxHeight10,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Expanded(
                child: AboutTile(
                  icon: AssetConstants.seat,
                  title: 'Type',
                  subtitle: seatArrangement.seatType == 'seat'
                      ? 'Seat'
                      : 'Stand',
                ),
              ),

              Flexible(
                child: AboutTile(
                  icon: AssetConstants.ticket,
                  title: 'Tickets',
                  subtitle:
                      '${seatArrangementBreakdown.ticketsSold} / ${seatArrangement.totalTickets}',
                ),
              ),

              Expanded(
                child: AboutTile(
                  icon: AssetConstants.rupee,
                  title: 'Earn',
                  subtitle: Utility.formatPrice(
                    seatArrangementBreakdown.revenue.toInt(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AboutTile extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;

  const AboutTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AnimatedGradientContainer(
        height: Dimens.thirty,
        width: Dimens.thirty,
        padding: Dimens.edgeInsetsAll(Dimens.eight),
        borderRadius: BorderRadius.circular(Dimens.eight),
        child: AppImage.svg(icon, color: AppColors.primaryColor),
      ),
      Dimens.boxWidth5,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: Styles.white14w400.copyWith(
              color: AppColors.colorC5C5C6,
              fontSize: Dimens.eleven,
            ),
          ),
          Text(
            subtitle,
            style: Styles.white14w400.copyWith(
              color: AppColors.whiteColor,
              fontWeight: FontWeight.bold,
              fontSize: Dimens.thirteen,
              fontFamily: Styles.fontFamilyNewake,
            ),
          ),
        ],
      ),
    ],
  );
}
