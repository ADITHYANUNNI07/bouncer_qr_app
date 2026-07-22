import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomPhoneField extends StatefulWidget {
  const CustomPhoneField({
    super.key,
    required this.textEditingController,
    required this.flagsButtonMargin,
    required this.flagsButtonPadding,
    required this.textStyle,
    required this.onSubmitted,
    required this.contentPadding,
    required this.constraintMinHeight,
    required this.constraintMaxHeight,
    this.showUnderLineBorder = false,
    required this.customPhoneFieldFor,
    this.labelWidget,
    required this.validator,
    required this.onCountryChanged,
    this.borderColor,
    this.initialCountryCode,
    this.readOnly,
    this.onTap,
    this.onChanged,
    this.disableLengthCheck,
    this.usephoneCode = false,
    this.autofocus = false,
    this.suffixWidget,
  });

  final TextEditingController textEditingController;
  final EdgeInsets flagsButtonMargin;
  final EdgeInsets flagsButtonPadding;
  final TextStyle textStyle;
  final Function(String v) onSubmitted;
  final void Function(Country)? onCountryChanged;
  final EdgeInsetsGeometry contentPadding;
  final double constraintMinHeight;
  final double constraintMaxHeight;
  final bool showUnderLineBorder;
  final CustomPhoneFieldFor customPhoneFieldFor;
  final Widget? labelWidget;
  final String? Function(String?)? validator;
  final Color? borderColor;
  final String? initialCountryCode;
  final bool? readOnly;
  final void Function()? onTap;
  final bool? disableLengthCheck;
  final dynamic Function(PhoneNumber)? onChanged;
  final bool? usephoneCode;
  final bool autofocus;
  final Widget? suffixWidget;
  @override
  State<CustomPhoneField> createState() => _CustomPhoneFieldState();
}

class _CustomPhoneFieldState extends State<CustomPhoneField> {
  late Country _selectedCountry;

  @override
  void initState() {
    super.initState();
    _initializeCountry();
  }

  @override
  void didUpdateWidget(CustomPhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCountryCode != oldWidget.initialCountryCode) {
      _initializeCountry();
    }
  }

  void _initializeCountry() {
    try {
      final countryService = CountryService();

      // Find country by dial code
      final dialCode = widget.initialCountryCode?.replaceAll('+', '') ?? '91';
      final country = countryService.getAll().firstWhere((c) {
        if (widget.usephoneCode == true) {
          return c.phoneCode == dialCode;
        }
        return c.countryCode == dialCode;
      }, orElse: () => countryService.findByCode('IN')!);

      _selectedCountry = country;
    } catch (e) {
      _selectedCountry = CountryService().findByCode('IN')!;
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    height: Dimens.fiftyFive,
    decoration: BoxDecoration(
      color: AppColors.color202020,
      border: Border.all(color: widget.borderColor ?? AppColors.color202020),
      borderRadius: BorderRadius.circular(Dimens.twelve),
    ),
    child: Row(
      children: [
        // Country code selector
        TapHandler.ripple(
          onTap: widget.readOnly == true
              ? null
              : () async {
                  final country = await CustomCountryPicker.showCountryPicker(
                    context,
                  );
                  if (country != null) {
                    setState(() {
                      _selectedCountry = country;
                    });
                    if (widget.onCountryChanged != null) {
                      widget.onCountryChanged!(country);
                    }
                    // Clear phone field when country changes to avoid validation issues
                    widget.textEditingController.clear();
                  }
                },
          child: Container(
            //margin: widget.flagsButtonMargin,
            padding: widget.flagsButtonPadding,
            child: Row(
              children: [
                Text(
                  CountryParser.flagEmoji(_selectedCountry),
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 4),
                // Country code
                Text('+${_selectedCountry.phoneCode}', style: widget.textStyle),
                const SizedBox(width: 4),
                // Dropdown icon
                const Icon(
                  Icons.arrow_drop_down,
                  size: 20,
                  color: AppColors.white54,
                ),
                // Vertical divider
                Container(
                  height: Dimens.twenty,
                  width: Dimens.one,
                  margin: Dimens.edgeInsetsSymmetric(horizontal: Dimens.eight),
                  color: AppColors.borderGreyColor,
                ),
              ],
            ),
          ),
        ),

        Expanded(
          child: TextFormField(
            autofocus: widget.autofocus,
            controller: widget.textEditingController,
            style: widget.textStyle,
            readOnly: widget.readOnly ?? false,
            onTap: widget.onTap,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: widget.onSubmitted,

            inputFormatters: [
              if (_selectedCountry.countryCode == 'US') ...[
                FilteringTextInputFormatter.deny(RegExp(r'[^0-9-]')),
                PhoneNumberFormatter(),
              ] else ...[
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
            ],
            onChanged: (value) {
              if (widget.onChanged != null) {
                final phoneNumber = PhoneNumber(
                  countryCode: '+${_selectedCountry.phoneCode}',
                  number: value,
                  countryISOCode: _selectedCountry.countryCode,
                );
                widget.onChanged!(phoneNumber);
              }
            },
            validator:
                widget.validator ??
                (value) {
                  if (value == null || value.isEmpty) {
                    return TranslatedStrings.pleaseEnterAValidPhone;
                  }

                  if (widget.disableLengthCheck == true) {
                    return null;
                  }

                  final phoneNumber = PhoneNumber(
                    countryCode: '+${_selectedCountry.phoneCode}',
                    number: value,
                    countryISOCode: _selectedCountry.countryCode,
                  );

                  if (!phoneNumber.isValidNumber()) {
                    return TranslatedStrings.pleaseEnterAValidPhone;
                  }

                  return null;
                },
            decoration: InputDecoration(
              suffix: widget.suffixWidget,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              fillColor: AppColors.transparent,
              filled: true,
              // label: widget.labelWidget,
              contentPadding: Dimens.edgeInsets10_0_10_0,
              errorStyle: Styles.redRegular14,
              hintText: TranslatedStrings.enterPhoneNumber,
              hintStyle: Styles.blackRegular15.copyWith(
                color: AppColors.whiteColor,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.never,
              alignLabelWithHint: true,
            ),
          ),
        ),
      ],
    ),
  );
}

class PhoneNumber {
  PhoneNumber({
    required this.countryCode,
    required this.number,
    required this.countryISOCode,
  });
  final String countryCode;
  final String number;
  final String countryISOCode;

  bool isValidNumber() {
    if (countryISOCode == 'US') {
      return number.length == 12;
    }

    if (countryISOCode == 'IN') {
      return number.length == 10;
    }
    final digitsOnly = number.replaceAll(RegExp(r'\D'), '');
    return digitsOnly.length >= 7 && digitsOnly.length <= 15;
  }
}

class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final newText = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

    var formattedText = '';

    for (var i = 0; i < newText.length; i++) {
      if (i == 3 || i == 6) {
        formattedText += '-';
      }
      formattedText += newText[i];
    }

    if (formattedText.length > 12) {
      formattedText = formattedText.substring(0, 12);
    }

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}

class CountryParser {
  static String flagEmoji(Country country) {
    final countryCode = country.countryCode.toUpperCase();
    return countryCode.replaceAllMapped(
      RegExp(r'[A-Z]'),
      (match) => String.fromCharCode(match.group(0)!.codeUnitAt(0) + 127397),
    );
  }
}

class CustomCountryPicker {
  static Future<Country?> showCountryPicker(BuildContext context) =>
      showModalBottomSheet<Country>(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (BuildContext context) => const CustomCountryPickerSheet(),
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      );
}

class CustomCountryPickerSheet extends StatefulWidget {
  const CustomCountryPickerSheet({super.key});

  @override
  State<CustomCountryPickerSheet> createState() =>
      _CustomCountryPickerSheetState();
}

class _CustomCountryPickerSheetState extends State<CustomCountryPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<Country> _filteredCountries = [];
  final List<Country> _allCountries = CountryService().getAll();

  @override
  void initState() {
    super.initState();
    _filteredCountries = _allCountries;
  }

  void _filterCountries(String query) {
    if (query.isEmpty) {
      setState(() => _filteredCountries = _allCountries);
    } else {
      setState(() {
        _filteredCountries = _allCountries
            .where(
              (country) =>
                  country.name.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    height: MediaQuery.of(context).size.height * 0.8,
    decoration: BoxDecoration(
      color: AppColors.blackColor,
      borderRadius: BorderRadius.vertical(top: Radius.circular(Dimens.twenty)),
      border: Border.all(color: AppColors.color202020),
    ),
    child: Column(
      children: [
        Padding(
          padding: Dimens.edgeInsets16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Dimens.boxWidth40,
              Text(
                TranslatedStrings.searchCountry,
                textAlign: TextAlign.center,
                style: Styles.whiteSemiBold18,
              ),
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.whiteColor),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        // Search Box
        Padding(
          padding: Dimens.edgeInsetsSymmetric(horizontal: Dimens.sixteen),
          child: CustomTextFormField(
            textEditingController: _searchController,
            onChanged: _filterCountries,
            hintText: TranslatedStrings.searchCountry,
            fillColor: AppColors.transparent,
            prefix: const Icon(
              CupertinoIcons.search,
              color: AppColors.color57585A,
            ),
          ),
        ),
        Dimens.boxHeight16,
        if (_filteredCountries.isEmpty)
          const Expanded(
            child: Center(child: AppImage.svg(AssetConstants.apple)),
          )
        else
          Expanded(
            child: ListView.builder(
              itemCount: _filteredCountries.length,
              itemBuilder: (context, index) {
                final country = _filteredCountries[index];
                return ListTile(
                  leading: Text(
                    CountryParser.flagEmoji(country),
                    style: Styles.white14w600,
                  ),
                  title: Text(country.name, style: Styles.white14w600),
                  onTap: () => Navigator.pop(context, country),
                );
              },
            ),
          ),
      ],
    ),
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
