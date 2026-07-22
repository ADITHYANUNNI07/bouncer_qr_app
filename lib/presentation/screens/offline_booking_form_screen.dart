import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class OfflineBookingFormScreen extends StatefulWidget {
  const OfflineBookingFormScreen({super.key});

  @override
  State<OfflineBookingFormScreen> createState() =>
      _OfflineBookingFormScreenState();
}

class _OfflineBookingFormScreenState extends State<OfflineBookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userNameController = TextEditingController();
  final _userPhoneController = TextEditingController();
  final _userEmailController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedPaymentMethod = 'CASH';
  String _selectedCountryCode = '+91';
  String _phoneNumber = '';
  bool _isLoading = false;

  final List<String> _paymentMethods = ['CASH', 'EASEBUZZ'];

  @override
  void dispose() {
    _userNameController.dispose();
    _userPhoneController.dispose();
    _userEmailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final eventProvider = Provider.of<EventProvider>(context, listen: false);

      if (eventProvider.selectedTicketIndex == null ||
          eventProvider.seatArrangements == null) {
        Utility.showToastMessage('Please select a ticket first');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final selectedTicket = eventProvider
          .seatArrangements!
          .seatArrangements[eventProvider.selectedTicketIndex!];

      // Use the phone number with country code from onChanged callback
      final phoneNumber = _phoneNumber.isNotEmpty
          ? _phoneNumber
          : _selectedCountryCode + _userPhoneController.text.trim();

      final response = await eventProvider.createOfflineBooking(
        seatCategory: selectedTicket.category,
        quantity: eventProvider.ticketCount,
        userName: _userNameController.text.trim(),
        userPhone: phoneNumber,
        userEmail: _userEmailController.text.trim(),
        paymentMethod: _selectedPaymentMethod,
        notes: _notesController.text.trim(),
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        if (response != null && response.status == 'success') {
          // Navigate to success screen
          context.push(RoutesPath.offlineBookingSuccessScreen, extra: response);
        } else {
          Utility.showToastMessage(
            response?.message ?? 'Failed to create booking',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        Utility.showToastMessage('Error: $e');
      }
    }
  }

  bool _isValidEmail(String email) =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();
    final selectedTicket =
        eventProvider.selectedTicketIndex != null &&
            eventProvider.seatArrangements != null
        ? eventProvider.seatArrangements!.seatArrangements[eventProvider
              .selectedTicketIndex!]
        : null;

    return Scaffold(
      backgroundColor: AppColors.blackColor,
      appBar: CustomAppBar(
        titleWidget: Text(
          'Offline Booking',
          style: Styles.white16w500.copyWith(
            fontFamily: Styles.fontFamilyNewake,
            fontWeight: FontWeight.normal,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: Dimens.edgeInsets16,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Booking Summary
                if (selectedTicket != null) ...[
                  Container(
                    width: double.infinity,
                    padding: Dimens.edgeInsets16,
                    decoration: BoxDecoration(
                      color: AppColors.color242424,
                      borderRadius: BorderRadius.circular(Dimens.twelve),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Booking Summary',
                          style: Styles.white16w500.copyWith(
                            fontFamily: Styles.fontFamilyNewake,
                          ),
                        ),
                        Dimens.boxHeight12,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Category:',
                              style: Styles.white14w400.copyWith(
                                color: AppColors.colorC5C5C6,
                              ),
                            ),
                            Text(
                              selectedTicket.category,
                              style: Styles.white14w400,
                            ),
                          ],
                        ),
                        Dimens.boxHeight8,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Quantity:',
                              style: Styles.white14w400.copyWith(
                                color: AppColors.colorC5C5C6,
                              ),
                            ),
                            Text(
                              '${eventProvider.ticketCount}',
                              style: Styles.white14w400,
                            ),
                          ],
                        ),
                        Dimens.boxHeight8,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Amount:',
                              style: Styles.white14w400.copyWith(
                                color: AppColors.colorC5C5C6,
                              ),
                            ),
                            Text(
                              selectedTicket.price == 0
                                  ? 'Free'
                                  : '₹${Utility.formatPrice(selectedTicket.price * eventProvider.ticketCount)}',
                              style: Styles.white14w400.copyWith(
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Dimens.boxHeight24,
                ],
                // User Name
                Text(
                  'Customer Name',
                  style: Styles.white14w400.copyWith(
                    fontSize: Dimens.twelve,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Dimens.boxHeight8,
                CustomTextFormField(
                  textEditingController: _userNameController,
                  hintText: 'Enter customer name',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter customer name';
                    }
                    if (value.length < 2) {
                      return 'Name must be at least 2 characters';
                    }
                    return null;
                  },
                ),
                Dimens.boxHeight16,
                // User Phone
                Text(
                  'Phone Number',
                  style: Styles.white14w400.copyWith(
                    fontSize: Dimens.twelve,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Dimens.boxHeight8,
                CustomPhoneField(
                  textEditingController: _userPhoneController,
                  flagsButtonMargin: Dimens.edgeInsets5_0_5_5,
                  flagsButtonPadding: Dimens.edgeInsets5_0_0_0,
                  textStyle: Styles.blackRegular15.copyWith(
                    color: AppColors.whiteColor,
                  ),
                  onSubmitted: (v) {
                    FocusScope.of(context).unfocus();
                  },
                  contentPadding: Dimens.edgeInsets0_0_0_20,
                  constraintMinHeight: Dimens.fiftySix,
                  constraintMaxHeight: Dimens.hundredFourtyFive,
                  customPhoneFieldFor: CustomPhoneFieldFor.login,
                  showUnderLineBorder: true,
                  initialCountryCode: _selectedCountryCode,
                  onChanged: (phoneNumber) {
                    setState(() {
                      _phoneNumber =
                          phoneNumber.countryCode + phoneNumber.number;
                      _selectedCountryCode = phoneNumber.countryCode;
                    });
                  },
                  onCountryChanged: (country) {
                    setState(() {
                      _selectedCountryCode = '+${country.phoneCode}';
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter phone number';
                    }
                    if (value.length < 10) {
                      return 'Please enter a valid phone number';
                    }
                    return null;
                  },
                ),
                Dimens.boxHeight16,
                // User Email
                Text(
                  'Email',
                  style: Styles.white14w400.copyWith(
                    fontSize: Dimens.twelve,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Dimens.boxHeight8,
                CustomTextFormField(
                  textEditingController: _userEmailController,
                  hintText: 'Enter email address',
                  textInputType: TextInputType.emailAddress,
                  inputFormatters: [
                    TextInputFormatter.withFunction(
                      (oldValue, newValue) => TextEditingValue(
                        text: newValue.text.toLowerCase(),
                        selection: newValue.selection,
                      ),
                    ),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter email address';
                    }
                    if (!_isValidEmail(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                Dimens.boxHeight16,
                // Payment Method
                Text(
                  'Payment Method',
                  style: Styles.white14w400.copyWith(
                    fontSize: Dimens.twelve,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Dimens.boxHeight8,
                ..._paymentMethods.map((method) {
                  final displayName = method == 'PAY_AT_GATE'
                      ? 'Pay at Gate'
                      : method == 'CASH'
                      ? 'Cash'
                      : 'Online';
                  return Padding(
                    padding: EdgeInsets.only(bottom: Dimens.twelve),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedPaymentMethod = method;
                        });
                      },
                      child: Container(
                        padding: Dimens.edgeInsets16,
                        decoration: BoxDecoration(
                          color: _selectedPaymentMethod == method
                              ? AppColors.color242424
                              : AppColors.blackColor,
                          borderRadius: BorderRadius.circular(Dimens.twelve),
                          border: Border.all(
                            color: _selectedPaymentMethod == method
                                ? AppColors.primaryColor
                                : AppColors.color242424,
                            width: _selectedPaymentMethod == method
                                ? Dimens.two
                                : Dimens.one,
                          ),
                        ),
                        child: Row(
                          children: [
                            CustomRadio(
                              value: method,
                              groupValue: _selectedPaymentMethod,
                              onChanged: (value) {
                                setState(() {
                                  _selectedPaymentMethod = value ?? method;
                                });
                              },
                              size: Dimens.twenty,
                              innerSize: Dimens.twelve,
                            ),
                            Dimens.boxWidth12,
                            Text(displayName, style: Styles.white14w400),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                Dimens.boxHeight16,
                // Notes
                Text(
                  'Notes (Optional)',
                  style: Styles.white14w400.copyWith(
                    fontSize: Dimens.twelve,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Dimens.boxHeight8,
                CustomTextFormField(
                  textEditingController: _notesController,
                  hintText: 'Enter any additional notes',
                  maxLines: 3,
                  minLines: 3,
                ),
                Dimens.boxHeight32,
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: Dimens.edgeInsets16,
        decoration: BoxDecoration(
          color: AppColors.blackColor,
          border: Border(
            top: BorderSide(color: AppColors.whiteColor.withOpacity(0.1)),
          ),
        ),
        child: SafeArea(
          child: CustomElevatedBtn(
            height: Dimens.fifty,
            width: double.infinity,
            isLoading: _isLoading,
            isEnabled: !_isLoading,
            onTap: _submitBooking,
            child: Text(
              'Create Booking',
              style: Styles.white16w500.copyWith(color: AppColors.blackColor),
            ),
          ),
        ),
      ),
    );
  }
}
