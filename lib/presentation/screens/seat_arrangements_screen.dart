import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class SeatArrangementsScreen extends StatelessWidget {
  const SeatArrangementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();

    // Load seat arrangements if not available
    if (eventProvider.seatArrangements == null &&
        !eventProvider.isLoadingSeatArrangements) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        eventProvider.fetchSeatArrangements();
      });
    }

    return _TimerWidget(eventProvider: eventProvider);
  }
}

class _TimerWidget extends StatefulWidget {
  const _TimerWidget({required this.eventProvider});

  final EventProvider eventProvider;

  @override
  State<_TimerWidget> createState() => _TimerWidgetState();
}

class _TimerWidgetState extends State<_TimerWidget> {
  final int minTickets = 1;
  Duration timerDuration = const Duration(minutes: 15);
  late Duration remaining;
  Timer? _timer;
  bool _dialogShown = false;
  bool isExpired = false;

  @override
  void initState() {
    super.initState();
    remaining = timerDuration;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (remaining > Duration.zero) {
          remaining -= const Duration(seconds: 1);
        } else {
          remaining = Duration.zero;
          _timer?.cancel();
          isExpired = true;
          if (!_dialogShown) {
            _dialogShown = true;
            Future.delayed(Duration.zero, () {
              Utility.showToastMessage(
                'Your booking time has ended. Please try again.',
              );
              Navigator.of(context).pop();
            });
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.blackColor,
    appBar: CustomAppBar(
      titleWidget: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            widget.eventProvider.bouncerStats?.eventTitle ??
                widget.eventProvider.seatArrangements?.eventTitle ??
                'Seat Arrangements',
            style: Styles.white16w500.copyWith(
              fontFamily: Styles.fontFamilyNewake,
              fontWeight: FontWeight.normal,
            ),
          ),
          Text(
            widget.eventProvider.bouncerStats?.venue ?? '',
            style: Styles.white12w400.copyWith(color: AppColors.colorC5C5C6),
          ),
        ],
      ),
    ),
    body: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Dimens.boxHeight16,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Dimens.sixteen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
              'Choose Tickets',
              style: Styles.white14w400.copyWith(
                fontSize: Dimens.sixteen,
                fontWeight: FontWeight.bold,
              ),
                ),
                Dimens.boxHeight4,
                Text(
                  'Tap on any ticket category to select and adjust quantity',
                  style: Styles.greyRegular12.copyWith(
                    color: AppColors.color808080,
                    fontSize: Dimens.twelve,
                  ),
                ),
              ],
            ),
          ),
          Dimens.boxHeight10,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Dimens.sixteen),
            child: Column(
              children: [
                if (widget.eventProvider.isLoadingSeatArrangements)
                  ...List.generate(
                    4,
                    (index) => Container(
                      width: double.infinity,
                      height: Dimens.hundred,
                      margin: EdgeInsets.symmetric(vertical: Dimens.four),
                      padding: EdgeInsets.all(Dimens.sixteen),
                      decoration: BoxDecoration(
                        color: AppColors.blackColor,
                        borderRadius: BorderRadius.circular(Dimens.twelve),
                        border: Border.all(
                          color: AppColors.color242424,
                          width: Dimens.one,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: Dimens.hundred,
                                    height: Dimens.sixteen,
                                    color: AppColors.color202020,
                                  ),
                                  Dimens.boxHeight8,
                                  Container(
                                    width: Dimens.eighty,
                                    height: Dimens.twelve,
                                    color: AppColors.color202020,
                                  ),
                                ],
                              ),
                              Container(
                                width: Dimens.sixty,
                                height: Dimens.thirty,
                                color: AppColors.color202020,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                else if (widget.eventProvider.seatArrangements == null)
                  Center(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.event_seat,
                          size: 64,
                          color: AppColors.colorC5C5C6,
                        ),
                        Dimens.boxHeight16,
                        Text(
                          'No seat arrangements found',
                          style: Styles.white16w400.copyWith(
                            color: AppColors.colorC5C5C6,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...List.generate(
                    widget
                        .eventProvider
                        .seatArrangements!
                        .seatArrangements
                        .length,
                    (index) {
                      final ticket = widget
                          .eventProvider
                          .seatArrangements!
                          .seatArrangements[index];
                      final isSelected =
                          widget.eventProvider.selectedTicketIndex == index;
                      final isDisabled = ticket.totalTickets <= 0;
                      final selectedCount = isSelected
                          ? widget.eventProvider.ticketCount
                          : 0;
                      return GestureDetector(
                        onTap: isDisabled
                            ? null
                            : () {
                                if (widget.eventProvider.selectedTicketIndex !=
                                    index) {
                                widget.eventProvider.selectTicket(index);
                              }
                              },
                        child: Container(
                          width: double.infinity,
                          margin: EdgeInsets.symmetric(vertical: Dimens.four),
                          padding: EdgeInsets.all(Dimens.sixteen),
                          decoration: BoxDecoration(
                            color: isDisabled
                                ? AppColors.blackColor.withOpacity(0.3)
                                : isSelected
                                ? AppColors.color242424
                                : AppColors.blackColor,
                            borderRadius: BorderRadius.circular(Dimens.twelve),
                            border: Border.all(
                              color: isDisabled
                                  ? AppColors.greyColor.withOpacity(0.3)
                                  : AppColors.color242424,
                              width: isSelected ? Dimens.two : Dimens.one,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ticket.category,
                                        style: Styles.white14w400.copyWith(
                                          fontFamily: Styles.fontFamilyNewake,
                                          color: isDisabled
                                                ? AppColors.greyColor
                                                      .withOpacity(0.5)
                                              : AppColors.whiteColor,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Dimens.boxHeight2,
                                      Text(
                                        isDisabled
                                            ? 'Sold Out'
                                            : ticket.price == 0
                                            ? 'Free Ticket'
                                            : '₹${Utility.formatPrice(ticket.price)}',
                                        style: Styles.whiteRegular12.copyWith(
                                          color: isDisabled
                                                ? AppColors.greyColor
                                                      .withOpacity(0.5)
                                              : AppColors.whiteColor,
                                        ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Dimens.boxHeight4,
                                        AnimatedGradientContainer(
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                ticket.seatType == 'seat'
                                                    ? Icons.event_seat_rounded
                                                    : Icons
                                                          .directions_walk_rounded,
                                                color: AppColors.primaryColor,
                                                size: Dimens.sixteen,
                                              ),
                                              SizedBox(width: Dimens.four),
                                              Text(
                                                ticket.seatType == 'seat'
                                                    ? 'Seat'
                                                    : 'Stand',
                                                style: Styles.whiteRegular12
                                                    .copyWith(
                                                      color: AppColors
                                                          .primaryColor,
                                                    ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: Dimens.eight,
                                            vertical: Dimens.four,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            Dimens.eight,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: Dimens.eight),
                                  if (isSelected) ...[
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: Dimens.eight,
                                        vertical: Dimens.four,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.color242424,
                                        borderRadius: BorderRadius.circular(
                                          Dimens.eight,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CounterButton(
                                          iconColor:
                                                selectedCount <= minTickets
                                              ? AppColors.greyColor
                                              : AppColors.whiteColor,
                                          icon: Icons.remove_rounded,
                                            onTap: selectedCount > minTickets
                                              ? () {
                                                  widget.eventProvider
                                                      .updateTicketCount(
                                                          selectedCount - 1,
                                                      );
                                                }
                                              : null,
                                        ),
                                          Container(
                                            constraints: BoxConstraints(
                                              minWidth: Dimens.fourty,
                                            ),
                                          child: Center(
                                            child: Text(
                                                '$selectedCount',
                                                style: Styles.white14w400
                                                    .copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                            ),
                                          ),
                                        ),
                                        CounterButton(
                                          iconColor:
                                                selectedCount >=
                                                  ticket.totalTickets
                                              ? AppColors.greyColor
                                              : AppColors.whiteColor,
                                          icon: Icons.add_rounded,
                                          onTap:
                                                selectedCount <
                                                  ticket.totalTickets
                                              ? () {
                                                  widget.eventProvider
                                                      .updateTicketCount(
                                                          selectedCount + 1,
                                                      );
                                                }
                                              : null,
                                        ),
                                      ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              Dimens.boxHeight8,
                              if (ticket.description != null &&
                                  ticket.description!.isNotEmpty)
                              Text(
                                  ticket.description!,
                                style: Styles.greyRegular12.copyWith(
                                  color: isDisabled
                                      ? AppColors.greyColor.withOpacity(0.3)
                                      : isSelected
                                      ? AppColors.color929293
                                      : AppColors.greyColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.color202020,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(Dimens.sixteen),
            topRight: Radius.circular(Dimens.sixteen),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Dimens.sixteen,
            vertical: Dimens.twentyFour,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getTotalTicketCount() == 0
                          ? ''
                          : '${_getTotalTicketCount()} tickets',
                      style: Styles.whiteRegular12,
                    ),
                    Text(
                      _getTotalTicketCount() == 0
                          ? ''
                          : _getTotalPrice() == 0
                                ? 'Free Ticket'
                          : '₹${Utility.formatPrice(_getTotalPrice())}',
                      style: Styles.white14w400.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: Dimens.sixteen,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: Dimens.fifty,
                width: MediaQuery.of(context).size.width * 0.46,
                child: CustomElevatedBtn(
                  onTap:
                      _getTotalTicketCount() > 0 &&
                          widget.eventProvider.selectedTicketIndex != null &&
                          !isExpired
                      ? () {
                          context.push(RoutesPath.offlineBookingFormScreen);
                        }
                      : null,
                  height: Dimens.fifty,
                  width: double.infinity,
                  child: Text(
                    'Continue',
                    style: Styles.white16w500.copyWith(
                      color: AppColors.blackColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  int _getTotalTicketCount() {
    if (widget.eventProvider.selectedTicketIndex == null) {
      return 0;
    }
    return widget.eventProvider.ticketCount;
  }

  double _getTotalPrice() {
    if (widget.eventProvider.selectedTicketIndex == null ||
        widget.eventProvider.seatArrangements == null) {
      return 0.0;
    }
    final selectedIndex = widget.eventProvider.selectedTicketIndex!;
    final ticket =
        widget.eventProvider.seatArrangements!.seatArrangements[selectedIndex];
    return (ticket.price * widget.eventProvider.ticketCount).toDouble();
  }
}

class CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color? iconColor;

  const CounterButton({
    super.key,
    required this.icon,
    this.onTap,
    this.iconColor = AppColors.whiteColor,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.color242424,
        borderRadius: BorderRadius.circular(Dimens.six),
          border: Border.all(color: AppColors.color57585A.withOpacity(0.5)),
        ),
      width: Dimens.thirty,
      height: Dimens.thirty,
      child: Icon(
        icon,
        color: iconColor ?? AppColors.whiteColor,
        size: Dimens.sixteen,
      ),
      ),
    );
}
