import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:redacted/redacted.dart';
import 'package:bouncer_qr_app/data/models/event_model.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class EventScreen extends StatefulWidget {
  const EventScreen({super.key});

  @override
  State<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends State<EventScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    // Add scroll listener for pagination
    _scrollController.addListener(_onScroll);

    // Load events after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<EventProvider>().fetchEvents();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<EventProvider>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: Dimens.edgeInsets16,
                child: Text(
                  'Our Events',
                  style: Styles.white18w400.copyWith(
                    fontSize: Dimens.twentyFour,
                    fontFamily: Styles.fontFamilyNewake,
                  ),
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SearchBarDelegate(
                child: Padding(
                  padding: Dimens.edgeInsets16,
                  child: CustomTextFormField(
                    textEditingController: _searchController,
                    hintText: 'Search events...',
                    onChanged: (value) {
                      setState(() => _isSearching = value.isNotEmpty);
                      context.read<EventProvider>().searchEvents(value);
                    },
                    prefix: Padding(
                      padding: Dimens.edgeInsets8,
                      child: AppImage.svg(
                        AssetConstants.search,
                        color: AppColors.colorC5C5C6,
                        height: Dimens.twenty,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Consumer<EventProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading && provider.events.isEmpty) {
                  return SliverPadding(
                    padding: Dimens.edgeInsets16,
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.55,
                        crossAxisSpacing: Dimens.sixteen,
                        mainAxisSpacing: Dimens.sixteen,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => const EventShimmerCard(),
                        childCount: 6,
                      ),
                    ),
                  );
                }

                if (provider.hasError) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const AppImage.svg(
                            AssetConstants.networkFailPlaceholder,
                            height: 100,
                            width: 100,
                            color: AppColors.colorC5C5C6,
                          ),
                          Dimens.boxHeight24,
                          Text(
                            'Failed to load events',
                            style: Styles.white16w400,
                          ),
                          Dimens.boxHeight16,
                          CustomElevatedBtn(
                            height: Dimens.fifty,
                            width: 200,
                            onTap: () => provider.fetchEvents(),
                            child: Text(
                              'Retry',
                              style: Styles.white16w400.copyWith(
                                color: AppColors.blackColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (provider.events.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const AppImage.svg(
                            AssetConstants.noDataPlaceholder,
                            height: 100,
                            width: 100,
                            color: AppColors.colorC5C5C6,
                          ),
                          Dimens.boxHeight24,
                          Text(
                            _isSearching
                                ? 'No events found'
                                : 'No events available',
                            style: Styles.white16w400,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: Dimens.edgeInsets16,
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.55,
                      crossAxisSpacing: Dimens.five,
                      mainAxisSpacing: Dimens.five,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          EventGridCard(event: provider.events[index]),
                      childCount: provider.events.length,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _SearchBarDelegate({required this.child});

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => Container(color: AppColors.blackColor, child: child);

  @override
  double get maxExtent => 80;

  @override
  double get minExtent => 80;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

class EventGridCard extends StatelessWidget {
  final EventModel event;

  const EventGridCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return GestureDetector(
      onTap: () => RouteManagement.goToEventDetail(context, event),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimens.fifteen),
          border: Border.all(color: AppColors.cavalry, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event image
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Dimens.fifteen),
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(Dimens.fifteen),
                      child: event.posterImage != null
                          ? Image.network(
                              width: double.infinity,
                              event.posterImage!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    color: AppColors.color1A1A1A,
                                    child: const Icon(
                                      Icons.event,
                                      color: AppColors.color808080,
                                      size: 40,
                                    ),
                                  ),
                            )
                          : Container(
                              color: AppColors.color1A1A1A,
                              child: const Icon(
                                Icons.event,
                                color: AppColors.color808080,
                                size: 40,
                              ),
                            ),
                    ),
                    if (event.statistics.isLive)
                      Positioned(
                        top: Dimens.ten,
                        right: Dimens.ten,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withValues(
                              alpha: 0.15,
                            ),
                            borderRadius: BorderRadius.circular(Dimens.eight),
                          ),
                          padding: Dimens.edgeInsets4,
                          child: LottieBuilder.asset(
                            AssetConstants.live,
                            width: Dimens.twenty,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Event details
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: Styles.white14w400.copyWith(
                        fontSize: Dimens.thirteen,
                        fontFamily: Styles.fontFamilyNewake,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Dimens.boxHeight2,
                    SubTileCard(
                      width: size.width * 0.35,
                      title: event.venue,
                      icon: AssetConstants.location,

                      iconSize: Dimens.eleven,
                      style: Styles.white14w400.copyWith(
                        fontSize: Dimens.eleven,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Dimens.boxHeight2,
                    Row(
                      children: [
                        SubTileCard(
                          // ignore: unnecessary_null_comparison
                          title: event.eventDate != null
                              ? intl.DateFormat(
                                  'h:mm a',
                                ).format(event.eventDate)
                              : '10AM',
                          icon: AssetConstants.clock,
                          iconSize: Dimens.eleven,
                          style: Styles.white14w400.copyWith(
                            fontSize: Dimens.eleven,
                          ),
                        ),
                        Dimens.boxWidth5,
                        Text(
                          '||',
                          style: Styles.white14w400.copyWith(
                            color: AppColors.primaryColor,
                            fontSize: Dimens.twelve,
                          ),
                        ),
                        Dimens.boxWidth5,
                        Text(
                          // ignore: unnecessary_null_comparison
                          event.eventDate != null
                              ? Utility.getDayWithSuffix(event.eventDate)
                              : 'Sat 25th Jul',
                          style: Styles.white14w400.copyWith(
                            fontSize: Dimens.eleven,
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SubTileCard(
                          title: event.statistics.totalTicketsSold.toString(),
                          icon: AssetConstants.ticketFill,
                        ),
                        SubTileCard(
                          title:
                              '₹${Utility.formatPrice(event.statistics.totalRevenue)}',
                          icon: AssetConstants.coinsvg,
                        ),
                      ],
                    ),
                    Dimens.boxWidth5,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SubTileCard extends StatelessWidget {
  const SubTileCard({
    super.key,
    required this.title,
    required this.icon,
    this.style,
    this.iconSize,
    this.width,
  });
  final String title;
  final String icon;
  final TextStyle? style;
  final double? iconSize;
  final double? width;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      AppImage.svg(
        icon,
        color: AppColors.primaryColor,
        height: iconSize ?? Dimens.fifteen,
        width: iconSize ?? Dimens.fifteen,
      ),
      Dimens.boxWidth5,
      SizedBox(
        width: width,
        child: Text(
          title,
          maxLines: 1,
          style:
              style ?? Styles.whiteRegular12.copyWith(fontSize: Dimens.eleven),
        ),
      ),
    ],
  );
}

class EventShimmerCard extends StatelessWidget {
  const EventShimmerCard({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(Dimens.fifteen),
      color: AppColors.blackColor,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Shimmer for event image
        Expanded(
          flex: 5,
          child:
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Dimens.fifteen),
                  color: AppColors.blackColor,
                ),
              ).redacted(
                context: context,
                redact: true,
                configuration: RedactedConfiguration(
                  redactedColor: AppColors.color202020,
                  defaultBorderRadius: BorderRadius.circular(Dimens.fifteen),
                  animationDuration: const Duration(milliseconds: 800),
                ),
              ),
        ),
        // Shimmer for event details
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Shimmer for title
                Container(
                  height: 16,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimens.fifteen),
                    color: AppColors.color1A1A1A,
                  ),
                ).redacted(
                  context: context,
                  redact: true,
                  configuration: RedactedConfiguration(
                    redactedColor: AppColors.color202020,
                    defaultBorderRadius: BorderRadius.circular(Dimens.fifteen),
                    animationDuration: const Duration(milliseconds: 800),
                  ),
                ),
                const SizedBox(height: 8),
                // Shimmer for venue
                Container(
                  height: 12,
                  width: MediaQuery.of(context).size.width * 0.3,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: AppColors.color1A1A1A,
                  ),
                ).redacted(
                  context: context,
                  redact: true,
                  configuration: RedactedConfiguration(
                    redactedColor: AppColors.color202020,
                    defaultBorderRadius: BorderRadius.circular(
                      Dimens.twentyFour,
                    ),
                    animationDuration: const Duration(milliseconds: 800),
                  ),
                ),
                const SizedBox(height: 8),
                // Shimmer for date
                Container(
                  height: 12,
                  width: MediaQuery.of(context).size.width * 0.25,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: AppColors.color1A1A1A,
                  ),
                ).redacted(
                  context: context,
                  redact: true,
                  configuration: RedactedConfiguration(
                    redactedColor: AppColors.color202020,
                    defaultBorderRadius: BorderRadius.circular(
                      Dimens.twentyFour,
                    ),
                    animationDuration: const Duration(milliseconds: 800),
                  ),
                ),
                const Spacer(),
                // Shimmer for price
                Container(
                  height: 14,
                  width: MediaQuery.of(context).size.width * 0.2,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: AppColors.color1A1A1A,
                  ),
                ).redacted(
                  context: context,
                  redact: true,
                  configuration: RedactedConfiguration(
                    redactedColor: AppColors.color202020,
                    defaultBorderRadius: BorderRadius.circular(
                      Dimens.twentyFour,
                    ),
                    animationDuration: const Duration(milliseconds: 800),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
