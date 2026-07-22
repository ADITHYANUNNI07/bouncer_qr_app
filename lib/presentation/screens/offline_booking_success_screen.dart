import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:bouncer_qr_app/data/models/offline_booking_response.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class OfflineBookingSuccessScreen extends StatelessWidget {
  const OfflineBookingSuccessScreen({super.key, required this.bookingResponse});

  final OfflineBookingResponse bookingResponse;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final eventProvider = context.watch<EventProvider>();
    final booking = bookingResponse.data.booking;
    final isSuccess = bookingResponse.status == 'success';

    // Group tickets by category and price
    final groupedTickets = <String, Map<int, int>>{};
    for (final ticket in booking.tickets) {
      final category = ticket.seatCategory;
      final price = ticket.ticketPrice;
      if (!groupedTickets.containsKey(category)) {
        groupedTickets[category] = {};
      }
      if (!groupedTickets[category]!.containsKey(price)) {
        groupedTickets[category]![price] = 0;
      }
      groupedTickets[category]![price] =
          groupedTickets[category]![price]! + ticket.quantity;
    }

    final totalTickets = booking.tickets.fold(
      0,
      (sum, ticket) => sum + ticket.quantity,
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              isSuccess ? AppColors.color1B5E20 : AppColors.redColor,
              AppColors.color202020,
              AppColors.blackColor,
            ],
          ),
        ),
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  Dimens.boxHeight28,
                  // Success/Failure Animation
                  SafeArea(
                    child: Lottie.asset(
                      isSuccess
                          ? AssetConstants.paymentSuccess
                          : AssetConstants.paymentFailed,
                      width: size.width * 0.40,
                      height: size.height * 0.2,
                    ),
                  ),
                  Dimens.boxHeight10,
                  // Status Message
                  Center(
                    child: Text(
                      isSuccess ? bookingResponse.message : 'Booking Failed',
                      style: Styles.white18w600,
                    ),
                  ),
                  Dimens.boxHeight25,
                  // Booking Details Card
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: Dimens.sixteen),
                    child: Card(
                      color: AppColors.color202020,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Dimens.sixteen),
                      ),
                      child: Container(
                        width: size.width,
                        padding: Dimens.edgeInsets16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Booking ID
                            if (isSuccess) ...[
                              GestureDetector(
                                onTap: () =>
                                    Utility.copyClipboard(booking.bookingId),
                                child: Row(
                                  children: [
                                    Text(
                                      'Booking ID',
                                      style: Styles.greyMedium12.copyWith(
                                        color: AppColors.whiteColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      booking.bookingId,
                                      style: Styles.greyMedium12.copyWith(
                                        color: AppColors.color929293,
                                      ),
                                    ),
                                    Dimens.boxWidth5,
                                    AppImage.svg(
                                      AssetConstants.copy,
                                      color: AppColors.color929293,
                                      width: Dimens.twelve,
                                      height: Dimens.twelve,
                                    ),
                                  ],
                                ),
                              ),
                              Dimens.boxHeight5,
                            ],
                            // Date
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Date',
                                  style: Styles.greyMedium12.copyWith(
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  DateFormat(
                                    'dd MMM yyyy hh:mm a',
                                  ).format(booking.createdAt),
                                  style: Styles.greyMedium12.copyWith(
                                    color: AppColors.color929293,
                                  ),
                                ),
                              ],
                            ),
                            Dimens.boxHeight5,
                            // Venue
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Venue',
                                  style: Styles.greyMedium12.copyWith(
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        eventProvider.bouncerStats?.venue ??
                                            'N/A',
                                        style: Styles.greyMedium12.copyWith(
                                          color: AppColors.color929293,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Dimens.boxHeight5,
                            // Ticket Count
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Ticket Count',
                                  style: Styles.greyMedium12.copyWith(
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '$totalTickets ${totalTickets == 1 ? 'Ticket' : 'Tickets'}',
                                  style: Styles.greyMedium12.copyWith(
                                    color: AppColors.color929293,
                                  ),
                                ),
                              ],
                            ),
                            Dimens.boxHeight5,
                            // Ticket Type
                            if (booking.tickets.isNotEmpty) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Ticket Type',
                                    style: Styles.greyMedium12.copyWith(
                                      color: AppColors.whiteColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    groupedTickets.length == 1
                                        ? booking.tickets.first.seatCategory
                                        : '${groupedTickets.length} Types Tickets',
                                    style: Styles.greyMedium12.copyWith(
                                      color: AppColors.color929293,
                                    ),
                                  ),
                                ],
                              ),
                              Dimens.boxHeight5,
                            ],
                            // Price
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Price',
                                  style: Styles.greyMedium12.copyWith(
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  booking.totalAmount == 0
                                      ? 'Free'
                                      : '₹${Utility.formatPrice(booking.totalAmount)}/-',
                                  style: Styles.greyMedium12.copyWith(
                                    color: AppColors.color929293,
                                  ),
                                ),
                              ],
                            ),
                            Dimens.boxHeight5,
                            // Payment Method
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Payment Method',
                                  style: Styles.greyMedium12.copyWith(
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  booking.paymentMethod == 'CASH'
                                      ? 'Cash'
                                      : booking.paymentMethod == 'EASEBUZZ'
                                      ? 'Online'
                                      : booking.paymentMethod,
                                  style: Styles.greyMedium12.copyWith(
                                    color: AppColors.color929293,
                                  ),
                                ),
                              ],
                            ),
                            Dimens.boxHeight5,
                            // Status
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Status',
                                  style: Styles.greyMedium12.copyWith(
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  booking.status,
                                  style: Styles.greyMedium12.copyWith(
                                    color: AppColors.color929293,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Seat Arrangements
                  if (isSuccess &&
                      booking.totalAmount != 0 &&
                      groupedTickets.isNotEmpty) ...[
                    Dimens.boxHeight10,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: Dimens.sixteen),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: Dimens.edgeInsetsSymmetric(
                              horizontal: Dimens.ten,
                            ),
                            child: Text(
                              'Seat Arrangements',
                              style: Styles.white14w600,
                            ),
                          ),
                          Dimens.boxHeight10,
                          Card(
                            color: AppColors.color202020,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                Dimens.sixteen,
                              ),
                            ),
                            child: Container(
                              width: size.width,
                              padding: Dimens.edgeInsets16,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ...groupedTickets.entries.map((
                                    categoryEntry,
                                  ) {
                                    final category = categoryEntry.key;
                                    final priceGroups = categoryEntry.value;
                                    return Padding(
                                      padding: Dimens.edgeInsets(
                                        bottom: Dimens.five,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: priceGroups.entries.map((
                                          priceEntry,
                                        ) {
                                          final price = priceEntry.key;
                                          final count = priceEntry.value;
                                          return Padding(
                                            padding: Dimens.edgeInsets(
                                              bottom: Dimens.two,
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    category,
                                                    style: Styles.greyMedium12
                                                        .copyWith(
                                                          color: AppColors
                                                              .whiteColor,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                  ),
                                                ),
                                                Text(
                                                  price == 0
                                                      ? '${count}x Free'
                                                      : '${count}x ₹${Utility.formatPrice(price)}',
                                                  style: Styles.greyMedium12
                                                      .copyWith(
                                                        color: AppColors
                                                            .color929293,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  // Customer Details
                  Dimens.boxHeight10,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: Dimens.sixteen),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: Dimens.edgeInsetsSymmetric(
                            horizontal: Dimens.ten,
                          ),
                          child: Text(
                            'Customer Details',
                            style: Styles.white14w600,
                          ),
                        ),
                        Dimens.boxHeight10,
                        Card(
                          color: AppColors.color202020,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(Dimens.sixteen),
                          ),
                          child: Container(
                            width: size.width,
                            padding: Dimens.edgeInsets16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildDetailRow('Name', booking.customerName),
                                Dimens.boxHeight5,
                                _buildDetailRow('Phone', booking.customerPhone),
                                Dimens.boxHeight5,
                                _buildDetailRow('Email', booking.customerEmail),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Total Amount Card
                  if (isSuccess && booking.totalAmount != 0) ...[
                    Dimens.boxHeight10,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: Dimens.sixteen),
                      child: Card(
                        color: AppColors.color202020,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimens.sixteen),
                        ),
                        child: Padding(
                          padding: Dimens.edgeInsets16,
                          child: Row(
                            children: [
                              AppImage.svg(
                                AssetConstants.bill,
                                color: AppColors.primaryColor,
                                width: Dimens.twentyFour,
                                height: Dimens.twentyFour,
                              ),
                              Dimens.boxWidth12,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Total Amount ₹${Utility.formatPrice(booking.totalAmount)}/-',
                                      style: Styles.white14w400,
                                    ),
                                    Dimens.boxHeight4,
                                    Text(
                                      'Includes Taxes & Fees',
                                      style: Styles.greyRegular12.copyWith(
                                        color: AppColors.color929293,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Dimens.boxHeight10,
                  ],
                  // Back Button
                  Dimens.boxHeight16,
                ],
              ),
            ),
            // Back Button
            Positioned(
              top: 0,
              left: 10,
              child: SafeArea(
                child: TapHandler(
                  onTap: () {
                    final eventProvider = Provider.of<EventProvider>(
                      context,
                      listen: false,
                    );
                    eventProvider.resetSeatSelection();
                    context.pop();
                    context.pop();
                    context.pop();
                  },
                  child: Container(
                    padding: Dimens.edgeInsets12,
                    decoration: BoxDecoration(
                      color: AppColors.blackColor.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: AppImage.svg(
                      height: Dimens.eighteen,
                      AssetConstants.back,
                      color: AppColors.whiteColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: Styles.greyMedium12.copyWith(
          color: AppColors.whiteColor,
          fontWeight: FontWeight.bold,
        ),
      ),
      Expanded(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: Styles.greyMedium12.copyWith(color: AppColors.color929293),
        ),
      ),
    ],
  );
}
