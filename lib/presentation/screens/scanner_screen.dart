// scanner_screen.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:bouncer_qr_app/data/models/scan_ticket_response.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/timezone_utils.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool _isScanned = false;
  bool _isLoading = false;
  bool _isProcessingPartialEntry = false;
  bool _isProcessingFullEntry = false;
  bool _showCamera = true;
  String? scannedCode;
  ScanTicketResponse? scanResult;

  Future<void> scanTicket(String ticketId) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      scanResult = null;
    });

    try {
      final eventProvider = Provider.of<EventProvider>(context, listen: false);
      final result = await eventProvider.scanTicket(ticketId);

      setState(() {
        scanResult = result;
        _isLoading = false;
        // Hide camera if scan is successful and has data
        if (result.isSuccess && result.data != null) {
          _showCamera = false;
        }
      });

      // Show success/error message
      if (result.isSuccess) {
        Utility.showToastMessage('Ticket scanned successfully!');
      } else {
        Utility.showToastMessage(result.message);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        scanResult = ScanTicketResponse(
          status: 'error',
          message: 'Failed to scan ticket: $e',
        );
      });
      Utility.showToastMessage('Error scanning ticket');
    }
  }

  Future<void> _markPartialEntry(String ticketId) async {
    if (_isProcessingPartialEntry || _isProcessingFullEntry) return;

    final ticket = scanResult?.data;
    if (ticket == null) return;

    // Show dialog to get entry counts by category
    final entryCounts = await _showCategoryEntryDialog();
    if (entryCounts == null || entryCounts.isEmpty) return;

    setState(() => _isProcessingPartialEntry = true);

    try {
      final eventProvider = Provider.of<EventProvider>(context, listen: false);

      // Convert entryCounts map to the format expected by API
      final entries = entryCounts.entries
          .where((entry) => entry.value > 0)
          .map(
            (entry) => {'seatCategory': entry.key, 'peopleCount': entry.value},
          )
          .toList();

      final result = await eventProvider.markEntryByCategory(
        ticket.sessionId,
        entries,
      );

      if (result.isSuccess) {
        Utility.showToastMessage('Partial entry marked successfully!');
        // Refresh ticket data
        setState(() {
          _showCamera = true;
          scanResult = null;
          scannedCode = null;
          _isScanned = false; // Reset scan state
          _isLoading = false;
        });
      } else {
        Utility.showToastMessage(result.message);
      }
    } catch (e) {
      Utility.showToastMessage('Error marking partial entry');
    } finally {
      setState(() => _isProcessingPartialEntry = false);
    }
  }

  Future<void> _markFullEntry(String ticketId) async {
    if (_isProcessingPartialEntry || _isProcessingFullEntry) return;

    final ticket = scanResult?.data;
    if (ticket == null) return;

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.blackColor,
        title: Text('Confirm Full Entry', style: Styles.white18w600),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to mark full entry for all remaining people?',
              style: Styles.white14w400.copyWith(color: AppColors.colorC5C5C6),
            ),
            Dimens.boxHeight16,
            Container(
              padding: Dimens.edgeInsets12,
              decoration: BoxDecoration(
                color: AppColors.color202020,
                borderRadius: BorderRadius.circular(Dimens.eight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildDetailRow(
                    'Remaining People',
                    '${ticket.sessionInfo.totalPeople - ticket.sessionInfo.enteredPeople}',
                  ),
                  Dimens.boxHeight8,
                  buildDetailRow(
                    'Total People',
                    '${ticket.sessionInfo.totalPeople}',
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: Styles.white14w500.copyWith(color: AppColors.color808080),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              foregroundColor: AppColors.blackColor,
            ),
            child: Text('Confirm', style: Styles.white14w500),
          ),
        ],
      ),
    );

    // If user cancelled, return early
    if (confirmed != true) return;

    setState(() => _isProcessingFullEntry = true);

    try {
      final eventProvider = Provider.of<EventProvider>(context, listen: false);
      final result = await eventProvider.markFullEntry(ticketId);

      if (result.isSuccess) {
        Utility.showSnackBar(
          context: context,
          message: 'Full entry marked successfully!',
          color: AppColors.greenColor,
        );
        AppLog.info('Full entry successful: ${result.data?.entryStatus}');
        // Show camera again for next scan after full entry is completed
        setState(() {
          _showCamera = true;
          scanResult = null;
          scannedCode = null;
          _isScanned = false; // Reset scan state
          _isLoading = false;
        });
      } else {
        AppLog.error('Full entry failed: ${result.message}');
        Utility.showToastMessage('Entry failed: ${result.message}');
      }
    } catch (e) {
      Utility.showToastMessage('Error marking full entry');
    } finally {
      setState(() => _isProcessingFullEntry = false);
    }
  }

  Future<Map<String, int>?> _showCategoryEntryDialog() async {
    final ticket = scanResult?.data;
    if (ticket == null) return null;

    // Get categories with remaining people
    final categoriesWithRemaining = ticket.sessionInfo.categories
        .where((category) => category.remainingPeople > 0)
        .toList();

    if (categoriesWithRemaining.isEmpty) {
      Utility.showToastMessage('No remaining people for any category');
      return null;
    }

    return showModalBottomSheet<Map<String, int>>(
      context: context,
      backgroundColor: AppColors.blackColor,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Dimens.twenty),
        ),
      ),
      builder: (context) =>
          _CategoryEntryBottomSheet(categories: categoriesWithRemaining),
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: WillPopScope(
      onWillPop: () async {
        final eventProvider = Provider.of<EventProvider>(
          context,
          listen: false,
        );
        unawaited(
          eventProvider.fetchBouncerEventStats(
            forceRefresh: true,
            context: context,
          ),
        );
        return true;
      },
      child: Scaffold(
        backgroundColor: AppColors.blackColor,
        appBar: const CustomAppBar(titleText: TranslatedStrings.qrCode),
        bottomNavigationBar:
            scanResult?.isSuccess == true && scanResult?.data != null
            ? _buildBottomBar(scanResult!.data!)
            : null,
        body: Column(
          children: [
            // Camera Scanner Section
            if (_showCamera)
              Expanded(
                child: Stack(
                  children: [
                    MobileScanner(
                      onDetect: (BarcodeCapture capture) async {
                        if (_isScanned) return;
                        final barcode = capture.barcodes.first;
                        final code = barcode.rawValue;

                        if (code != null) {
                          setState(() {
                            _isScanned = true;
                            scannedCode = code;
                          });

                          await scanTicket(code);
                        }
                      },
                    ),
                    Center(
                      child: Container(
                        width: 250,
                        height: 250,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.secondaryColor,
                            width: 4,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 30,
                      left: 0,
                      right: 0,
                      child: Text(
                        TranslatedStrings.scanQrCodeForEntry,
                        textAlign: TextAlign.center,
                        style: Styles.white14w400.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Scanned Data Display
            Expanded(
              child: Container(
                width: double.infinity,
                padding: Dimens.edgeInsets16,
                decoration: const BoxDecoration(color: AppColors.blackColor),
                child: _isLoading
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: AppColors.primaryColor,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Scanning ticket...',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      )
                    : scanResult == null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.qr_code_scanner,
                              size: 80,
                              color: AppColors.colorC5C5C6,
                            ),
                            Dimens.boxHeight16,
                            Text(
                              'Scan a ticket to view details',
                              style: Styles.white16w500.copyWith(
                                color: AppColors.colorC5C5C6,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : _buildTicketDetails(),
              ),
            ),

            // Back to Dashboard Button
            // Padding(
            //   padding: const EdgeInsets.all(16.0),
            //   child: CustomElevatedBtn(
            //     height: Dimens.fifty,
            //     width: double.infinity,
            //     onTap: () {
            //       Navigator.pop(context);
            //     },
            //     child: Text(
            //       'Back to Dashboard',
            //       style: Styles.white16w500.copyWith(
            //         color: AppColors.blackColor,
            //       ),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    ),
  );

  Widget _buildTicketDetails() {
    if (scanResult == null) return const SizedBox.shrink();

    if (!scanResult!.isSuccess || scanResult!.data == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: Colors.red),
            Dimens.boxHeight16,
            Text(
              'Scan Failed',
              style: Styles.white18w600.copyWith(color: Colors.red),
            ),
            Dimens.boxHeight8,
            Text(
              scanResult!.message,
              style: Styles.white14w400.copyWith(color: AppColors.colorC5C5C6),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final ticket = scanResult!.data!;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Header
          Container(
            width: double.infinity,
            padding: Dimens.edgeInsetsSymmetric(
              horizontal: Dimens.eight,
              vertical: Dimens.eight,
            ),
            decoration: BoxDecoration(
              color: _getStatusColor(ticket.entryStatus),
              borderRadius: BorderRadius.circular(Dimens.twelve),
            ),
            child: Row(
              children: [
                Icon(
                  _getStatusIcon(ticket.entryStatus),
                  size: Dimens.fourteen,
                  color: Colors.white,
                ),
                Dimens.boxWidth2,
                Text(
                  ticket.entryStatus == 'COMPLETED'
                      ? 'ALREADY SCANNED'
                      : ticket.entryStatus.toUpperCase(),
                  style: Styles.white18w600.copyWith(fontSize: Dimens.fourteen),
                ),
                const Spacer(),
                Text(
                  'Scanned: ${TimezoneUtils.formatUTCtoISTDefault(ticket.scannedAt)}',
                  style: Styles.white12w400.copyWith(fontSize: Dimens.ten),
                ),
              ],
            ),
          ),
          Dimens.boxHeight8,
          _buildInfoSection('Session Summary', [
            buildDetailRow(
              'Total Tickets',
              ticket.sessionInfo.totalTickets.toString(),
            ),
            buildDetailRow(
              'Entered Tickets',
              ticket.sessionInfo.enteredTickets.toString(),
            ),
            buildDetailRow(
              'Total People',
              '${ticket.sessionInfo.enteredPeople}/${ticket.sessionInfo.totalPeople}',
              isTotal: true,
            ),
          ]),
          Dimens.boxHeight8,

          // Category Summary Table
          _buildCategorySummaryTable(ticket.sessionInfo.tickets),
          Dimens.boxHeight16,
          // User Info
          _buildInfoSection('User Information', [
            buildDetailRow('Name', ticket.userInfo.name),
            buildDetailRow('Email', ticket.userInfo.email),
            buildDetailRow(
              'Phone',
              '${ticket.userInfo.countryCode} ${ticket.userInfo.phoneNumber}',
            ),
          ]),
          Dimens.boxHeight8,

          // Ticket Info
          _buildInfoSection('Ticket Details', [
            buildDetailRow(
              'Ticket ID',
              ticket.ticketId,
              isCopyable: true,
              copyValue: ticket.ticketId,
            ),
            buildDetailRow(
              'Category',
              _getCategoryDisplay(ticket.sessionInfo.tickets),
            ),
            // buildDetailRow('Price', _getTotalPriceDisplay(ticket)),
            buildDetailRow(
              'Status',
              ticket.status,
              isStatus: true,
              isSuccess: ticket.status == 'ACTIVE',
            ),
          ]),
          Dimens.boxHeight8,

          // Entry Info
          // _buildInfoSection('Entry Details', [
          //   buildDetailRow(
          //     'Entry Status',
          //     ticket.entryStatus == 'COMPLETED'
          //         ? 'Already Scanned'
          //         : ticket.entryStatus,
          //     isStatus: true,
          //     isSuccess: ticket.entryStatus != 'COMPLETED',
          //   ),
          //   buildDetailRow('People Allowed', ticket.peopleAllowed.toString()),
          //   buildDetailRow('People Entered', ticket.peopleEntered.toString()),
          //   buildDetailRow(
          //     'People Remaining',
          //     ticket.peopleRemaining.toString(),
          //   ),
          // ]),
          // Dimens.boxHeight16,

          // Coupon Information
          if (ticket.couponInfo?.hasDiscount == true) ...[
            _buildCouponSection(ticket.couponInfo!),
            Dimens.boxHeight8,
          ],
          // Session Summary

          // Other Tickets in Session
          if (ticket.sessionInfo.tickets.length > 1) ...[
            _buildTicketsSection(ticket.sessionInfo.tickets),
            Dimens.boxHeight8,
          ],

          // Scan Info
          _buildInfoSection('Scan Details', [
            buildDetailRow(
              'Scanned At',
              TimezoneUtils.formatUTCtoISTDefault(ticket.scannedAt),
            ),
          ]),
          Dimens.boxHeight8,
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: Dimens.edgeInsetsSymmetric(horizontal: Dimens.ten),
        child: Text(title, style: Styles.white14w600),
      ),
      Dimens.boxHeight8,
      Card(
        color: AppColors.color202020,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.sixteen),
        ),
        child: Container(
          width: double.infinity,
          padding: Dimens.edgeInsets16,
          child: Column(
            children: children
                .map(
                  (child) => Padding(
                    padding: EdgeInsets.only(bottom: Dimens.five),
                    child: child,
                  ),
                )
                .toList(),
          ),
        ),
      ),
    ],
  );

  Widget _buildCategorySummaryTable(List<TicketInfo> tickets) {
    // Group tickets by category
    final categoryMap = <String, int>{};
    for (final ticket in tickets) {
      categoryMap[ticket.seatCategory] =
          (categoryMap[ticket.seatCategory] ?? 0) + 1;
    }

    // Sort categories alphabetically
    final sortedCategories = categoryMap.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    // Calculate total tickets
    final totalTickets = tickets.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: Dimens.edgeInsetsSymmetric(horizontal: Dimens.ten),
          child: Text('Tickets by Category', style: Styles.white14w600),
        ),
        Dimens.boxHeight10,
        Card(
          color: AppColors.color202020,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimens.sixteen),
          ),
          child: Container(
            width: double.infinity,
            padding: Dimens.edgeInsets16,
            child: Column(
              children: [
                // Table Rows
                ...sortedCategories.map((entry) {
                  final category = entry.key;
                  final count = entry.value;
                  return Padding(
                    padding: EdgeInsets.only(bottom: Dimens.five),
                    child: buildDetailRow(
                      category,
                      '$count ${count == 1 ? 'Ticket' : 'Tickets'}',
                    ),
                  );
                }).toList(),
                // Total Row
                Padding(
                  padding: EdgeInsets.only(top: Dimens.five),
                  child: buildDetailRow(
                    'Total',
                    '$totalTickets ${totalTickets == 1 ? 'Ticket' : 'Tickets'}',
                    isTotal: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTicketsSection(List<TicketInfo> tickets) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: Dimens.edgeInsetsSymmetric(horizontal: Dimens.ten),
        child: Text('All Tickets in Session', style: Styles.white14w600),
      ),
      Dimens.boxHeight10,
      Card(
        color: AppColors.color202020,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.sixteen),
        ),
        child: Container(
          width: double.infinity,
          padding: Dimens.edgeInsets16,
          child: Column(children: tickets.map(_buildTicketRow).toList()),
        ),
      ),
    ],
  );

  Widget _buildCouponSection(CouponInfo couponInfo) => !couponInfo.hasDiscount
      ? const SizedBox.shrink()
      : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: Dimens.edgeInsetsSymmetric(horizontal: Dimens.ten),
              child: Text('Coupon Information', style: Styles.white14w600),
            ),
            Dimens.boxHeight10,
            Card(
              color: AppColors.color202020,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dimens.sixteen),
              ),
              child: Container(
                width: double.infinity,
                padding: Dimens.edgeInsets16,
                child: Column(
                  children: [
                    // Coupon Code (only show if coupon code exists)
                    if (couponInfo.couponCode.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(bottom: Dimens.five),
                        child: buildDetailRow(
                          'Coupon Code',
                          couponInfo.couponCode,
                        ),
                      ),
                    // Original Amount
                    Padding(
                      padding: EdgeInsets.only(bottom: Dimens.five),
                      child: buildDetailRow(
                        'Original Amount',
                        '₹${Utility.formatPrice(couponInfo.originalAmount)}',
                      ),
                    ),
                    // Discount Amount
                    if (couponInfo.hasDiscount)
                      Padding(
                        padding: EdgeInsets.only(bottom: Dimens.five),
                        child: buildDetailRow(
                          'Discount Amount',
                          '₹${Utility.formatPrice(couponInfo.discountAmount)}',
                        ),
                      ),
                    // Final Amount
                    Padding(
                      padding: EdgeInsets.only(bottom: Dimens.five),
                      child: buildDetailRow(
                        'Final Amount',
                        '₹${Utility.formatPrice(couponInfo.finalAmount)}',
                      ),
                    ),
                    // Applied At (only show if coupon was actually applied)
                    if (couponInfo.hasDiscount)
                      Padding(
                        padding: EdgeInsets.only(bottom: Dimens.five),
                        child: buildDetailRow(
                          'Applied At',
                          TimezoneUtils.formatUTCtoISTDefault(
                            couponInfo.appliedAt,
                          ),
                        ),
                      ),
                    // Savings Summary
                    if (couponInfo.hasDiscount) ...[
                      Dimens.boxHeight12,
                      Container(
                        width: double.infinity,
                        padding: Dimens.edgeInsets12,
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(Dimens.eight),
                          border: Border.all(
                            color: Colors.green.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.savings,
                              color: Colors.green,
                              size: Dimens.twenty,
                            ),
                            Dimens.boxWidth12,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Savings',
                                    style: Styles.white14w400.copyWith(
                                      color: AppColors.colorC5C5C6,
                                    ),
                                  ),
                                  Text(
                                    '₹${Utility.formatPrice(couponInfo.discountAmount)}',
                                    style: Styles.white16w600.copyWith(
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );

  Widget _buildBottomBar(ScanTicketData ticket) {
    final totalPeople = ticket.sessionInfo.totalPeople;
    final enteredPeople = ticket.sessionInfo.enteredPeople;
    final remainingPeople = totalPeople - enteredPeople;
    final allPeopleEntered = totalPeople == enteredPeople;

    if (allPeopleEntered) {
      // Show message when all people have entered
      return Container(
        padding: Dimens.edgeInsetsSymmetric(
          horizontal: Dimens.sixteen,
          vertical: Dimens.twelve,
        ),
        decoration: const BoxDecoration(
          color: AppColors.blackColor,
          border: Border(
            top: BorderSide(color: AppColors.color1A1A1A, width: 1),
          ),
        ),
        child: SafeArea(
          child: Container(
            padding: Dimens.edgeInsetsSymmetric(vertical: Dimens.twelve),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle,
                  color: AppColors.greenColor,
                  size: Dimens.twentyFour,
                ),
                Dimens.boxWidth8,
                Text(
                  'All people entered',
                  style: Styles.white16w600.copyWith(
                    color: AppColors.greenColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Show entry buttons when there are remaining people
    if (remainingPeople > 0) {
      return _buildEntryActionButtons(ticket, remainingPeople);
    }

    // Return empty container if no buttons should be shown
    return const SizedBox.shrink();
  }

  Widget _buildEntryActionButtons(
    ScanTicketData ticket,
    int remainingPeople,
  ) => Container(
    padding: Dimens.edgeInsetsSymmetric(
      horizontal: Dimens.sixteen,
      vertical: Dimens.twelve,
    ),
    decoration: const BoxDecoration(
      color: AppColors.blackColor,
      border: Border(top: BorderSide(color: AppColors.color1A1A1A, width: 1)),
    ),
    child: SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Remaining People: $remainingPeople',
            style: Styles.white14w500.copyWith(color: AppColors.primaryColor),
          ),
          Dimens.boxHeight12,
          Row(
            children: [
              // Partial Entry Button
              Expanded(
                child: CustomElevatedBtn(
                  height: Dimens.fifty,
                  width: double.infinity,
                  isEnabled:
                      !_isProcessingPartialEntry && !_isProcessingFullEntry,
                  isLoading: _isProcessingPartialEntry,
                  onTap: () => _markPartialEntry(ticket.ticketId),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.groups,
                        color: AppColors.blackColor,
                        size: Dimens.twenty,
                      ),
                      Dimens.boxWidth8,
                      Text(
                        'Partial Entry',
                        style: Styles.white14w500.copyWith(
                          color: AppColors.blackColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Dimens.boxWidth12,
              // Full Entry Button
              Expanded(
                child: CustomElevatedBtn(
                  height: Dimens.fifty,
                  width: double.infinity,
                  isEnabled:
                      !_isProcessingPartialEntry && !_isProcessingFullEntry,
                  isLoading: _isProcessingFullEntry,
                  onTap: () => _markFullEntry(ticket.ticketId),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.how_to_reg,
                        color: AppColors.blackColor,
                        size: Dimens.twenty,
                      ),
                      Dimens.boxWidth8,
                      Text(
                        'Full Entry',
                        style: Styles.white14w500.copyWith(
                          color: AppColors.blackColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _buildTicketRow(TicketInfo ticket) {
    final isCompleted = ticket.isCompleted;
    return Container(
      margin: EdgeInsets.only(bottom: Dimens.eight),
      padding: Dimens.edgeInsets12,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimens.eight),
        border: Border.all(
          color: isCompleted
              ? Colors.red.withOpacity(0.3)
              : Colors.orange.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket.ticketId,
                  style: Styles.white14w500.copyWith(fontSize: Dimens.twelve),
                ),
                Text(
                  '${ticket.seatCategory} • ${ticket.peopleEntered}/${ticket.peopleAllowed} people',
                  style: Styles.white14w400.copyWith(
                    color: AppColors.colorC5C5C6,
                    fontSize: Dimens.twelve,
                  ),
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
              // color: isCompleted ? Colors.red : Colors.orange,
              borderRadius: BorderRadius.circular(Dimens.twelve),
            ),
            child: Text(
              ticket.entryStatus == 'COMPLETED'
                  ? 'SCANNED'
                  : ticket.entryStatus,
              style: Styles.white14w500.copyWith(
                color: isCompleted ? Colors.red : Colors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      case 'active':
        return Colors.blue;
      case 'inactive':
        return Colors.red;
      default:
        return AppColors.primaryColor;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Icons.error_outline_rounded;
      case 'pending':
        return Icons.schedule;
      case 'active':
        return Icons.play_circle;
      case 'inactive':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  /// Gets the category display text based on ticket categories
  String _getCategoryDisplay(List<TicketInfo> tickets) {
    if (tickets.isEmpty) return 'N/A';

    // Get unique categories
    final uniqueCategories = tickets
        .map((t) => t.seatCategory)
        .toSet()
        .toList();

    if (uniqueCategories.length == 1) {
      // Single category - show the category name
      return uniqueCategories.first;
    } else {
      // Multiple categories - show first category + "Multiple"
      return '${uniqueCategories.first} + ${uniqueCategories.length - 1} more';
    }
  }

  /// Gets the total price display text
  String _getTotalPriceDisplay(ScanTicketData ticket) {
    // If coupon info is available and has final amount, use that
    if (ticket.couponInfo != null && ticket.couponInfo!.finalAmount > 0) {
      final totalAmount =
          ticket.couponInfo!.finalAmount * ticket.sessionInfo.totalTickets;
      return '₹${Utility.formatPrice(totalAmount.toInt())}';
    }

    // Otherwise, calculate total from ticket price and total tickets
    final totalPrice = ticket.ticketPrice;
    return '₹${Utility.formatPrice(totalPrice.toInt())}';
  }
}

/// Bottom sheet widget for category entry selection
class _CategoryEntryBottomSheet extends StatefulWidget {
  final List<CategoryInfo> categories;

  const _CategoryEntryBottomSheet({required this.categories});

  @override
  State<_CategoryEntryBottomSheet> createState() =>
      _CategoryEntryBottomSheetState();
}

class _CategoryEntryBottomSheetState extends State<_CategoryEntryBottomSheet> {
  late final Map<String, int> categoryCounts;
  late final Map<String, int> maxCounts;

  @override
  void initState() {
    super.initState();
    // Initialize counts map with 0 for each category
    categoryCounts = {};
    maxCounts = {};

    for (final category in widget.categories) {
      categoryCounts[category.seatCategory] = 0;
      maxCounts[category.seatCategory] = category.remainingPeople;
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
    child: SafeArea(
      child: Container(
        padding: Dimens.edgeInsets16,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: EdgeInsets.only(bottom: Dimens.sixteen),
                decoration: BoxDecoration(
                  color: AppColors.color808080,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select Entry Count by Category',
                  style: Styles.white18w600,
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close, color: AppColors.color808080),
                ),
              ],
            ),
            Dimens.boxHeight8,

            // Categories list
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: widget.categories.map((category) {
                    final categoryName = category.seatCategory;
                    final currentCount = categoryCounts[categoryName] ?? 0;
                    final maxCount = maxCounts[categoryName] ?? 0;

                    return Padding(
                      padding: EdgeInsets.only(bottom: Dimens.eight),
                      child: Container(
                        padding: Dimens.edgeInsets16,
                        decoration: BoxDecoration(
                          color: AppColors.color202020,
                          borderRadius: BorderRadius.circular(Dimens.twelve),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    categoryName,
                                    style: Styles.white12w600,
                                  ),
                                ),
                                const Spacer(), // Decrement Button
                                GestureDetector(
                                  onTap: currentCount > 0
                                      ? () => setState(() {
                                          categoryCounts[categoryName] =
                                              currentCount - 1;
                                        })
                                      : null,
                                  child: Container(
                                    width: Dimens.twentyFive,
                                    height: Dimens.twentyFive,
                                    decoration: BoxDecoration(
                                      color: currentCount > 0
                                          ? AppColors.primaryColor
                                          : AppColors.color1A1A1A,
                                      borderRadius: BorderRadius.circular(
                                        Dimens.five,
                                      ),
                                      border: Border.all(
                                        color: currentCount > 0
                                            ? AppColors.primaryColor
                                            : AppColors.color808080,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.remove,
                                      color: currentCount > 0
                                          ? AppColors.blackColor
                                          : AppColors.color808080,
                                      size: Dimens.sixteen,
                                    ),
                                  ),
                                ),
                                // Count Display
                                Container(
                                  width: Dimens.thirty,
                                  alignment: Alignment.center,
                                  child: Text(
                                    currentCount.toString(),
                                    style: Styles.white18w600.copyWith(
                                      fontSize: Dimens.sixteen,
                                      color: AppColors.whiteColor,
                                    ),
                                  ),
                                ),
                                // Increment Button
                                GestureDetector(
                                  onTap: currentCount < maxCount
                                      ? () => setState(() {
                                          categoryCounts[categoryName] =
                                              currentCount + 1;
                                        })
                                      : null,
                                  child: Container(
                                    width: Dimens.twentyFive,
                                    height: Dimens.twentyFive,
                                    decoration: BoxDecoration(
                                      color: currentCount < maxCount
                                          ? AppColors.primaryColor
                                          : AppColors.color1A1A1A,
                                      borderRadius: BorderRadius.circular(
                                        Dimens.five,
                                      ),
                                      border: Border.all(
                                        color: currentCount < maxCount
                                            ? AppColors.primaryColor
                                            : AppColors.color808080,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.add,
                                      color: currentCount < maxCount
                                          ? AppColors.blackColor
                                          : AppColors.color808080,
                                      size: Dimens.sixteen,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Dimens.boxHeight8,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Spacer(),
                                // Max count display
                                Text(
                                  'Max: $maxCount',
                                  style: Styles.white12w400.copyWith(
                                    color: AppColors.colorC5C5C6,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            Dimens.boxHeight20,
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.color808080),
                      padding: EdgeInsets.symmetric(vertical: Dimens.sixteen),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Dimens.twelve),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: Styles.white14w500.copyWith(
                        color: AppColors.color808080,
                      ),
                    ),
                  ),
                ),
                Dimens.boxWidth12,
                Expanded(
                  flex: 2,
                  child: CustomElevatedBtn(
                    height: Dimens.fifty,
                    width: double.infinity,
                    onTap: () {
                      // Filter out categories with 0 count
                      final filteredCounts = Map<String, int>.fromEntries(
                        categoryCounts.entries.where(
                          (entry) => entry.value > 0,
                        ),
                      );
                      Navigator.of(context).pop(filteredCounts);
                    },
                    child: Text(
                      'Confirm',
                      style: Styles.white14w500.copyWith(
                        color: AppColors.blackColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Dimens.boxHeight16,
          ],
        ),
      ),
    ),
  );
}

/// Builds a detail row widget with label and value
Widget buildDetailRow(
  String label,
  String value, {
  bool isStatus = false,
  bool isSuccess = false,
  bool isTotal = false,
  bool isCopyable = false,
  String? copyValue,
}) => TapHandler(
  onTap: () {
    if (isCopyable) {
      Utility.copyClipboard(copyValue ?? value);
    }
  },
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: Styles.greyMedium12.copyWith(
          color: AppColors.whiteColor,
          fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      const Spacer(),
      if (isStatus)
        buildStatusChip(value, isSuccess)
      else
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: Styles.greyMedium12.copyWith(
                  color: isTotal
                      ? AppColors.primaryColor
                      : AppColors.color929293,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      if (isCopyable) ...[
        Dimens.boxWidth5,
        AppImage.svg(
          AssetConstants.copy,
          color: AppColors.color929293,
          width: Dimens.twelve,
          height: Dimens.twelve,
        ),
      ],
    ],
  ),
);

/// Builds a status chip widget
Widget buildStatusChip(String value, bool isSuccess) => Container(
  padding: Dimens.edgeInsetsSymmetric(
    horizontal: Dimens.eight,
    vertical: Dimens.four,
  ),
  decoration: BoxDecoration(
    color: isSuccess
        ? Colors.green.withOpacity(0.2)
        : Colors.red.withOpacity(0.2),
    borderRadius: BorderRadius.circular(Dimens.four),
  ),
  child: Text(
    value,
    style: Styles.white14w400.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: isSuccess ? Colors.green : Colors.red,
    ),
  ),
);
