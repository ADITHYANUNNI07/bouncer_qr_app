// ignore_for_file: collection_methods_unrelated_type

import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' as intl;
import 'package:intl/intl.dart';
import 'package:maps_launcher/maps_launcher.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:bouncer_qr_app/main.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/device_info_manager.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';
import 'package:url_launcher/url_launcher.dart';

class Utility {
  static Future<bool> get isNetworkAvailable async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains([
      ConnectivityResult.mobile,
      ConnectivityResult.wifi,
      ConnectivityResult.ethernet,
    ])) {
      return true;
    }
    {
      return false;
    }
  }

  static bool isEmail({required String email}) =>
      EmailValidator.validate(email);
  static Future<void> openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Could not launch $url');
    }
  }

  static bool isLoading = false;
  static String country = '';
  static String city = '';

  static String? myAccountId;
  static void setAccountId(String? accountId) async {
    myAccountId = accountId;
  }

  static void openMapWithDirections(
    double lat,
    double lng,
    String location,
  ) async {
    await MapsLauncher.launchCoordinates(lat, lng, location);
  }

  static Future<Map<String, String>> commonTokenHeader({
    required String token,
  }) async {
    final sessionManager = SessionManager.instance;
    final deviceManager = DeviceInfoManager.instance;

    final results = await Future.wait([
      sessionManager.city(),
      sessionManager.getCountry(),
      sessionManager.getLat(),
      sessionManager.getlng(),
      getIP(),
    ]);
    final city = results[0];
    final country = results[1];
    final latitude = results[2];
    final longitude = results[3];
    return {
      'Content-Type': 'application/json',
      'authorization': token,
      'lan': 'en',
      'platform': deviceManager.deviceTypeCode,
      'city': city.isNotEmpty ? city : 'Mohali',
      'country': country.isNotEmpty ? country : 'India',
      'longitude': longitude.isNotEmpty ? longitude : '76.7179',
      'latitude': latitude.isNotEmpty ? latitude : '30.7046',
    };
  }

  static Future<dynamic> imagePreview({
    required BuildContext context,
    String image = '',
    List<String>? imagesList,
  }) => showDialog(
    context: context,
    barrierColor: Colors.transparent,
    builder: (context) => Stack(
      children: [
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(color: Colors.black.withValues(alpha: 0.4)),
        ),
        imagesList == null
            ? Center(
                child: AppImage.network(
                  image,
                  fit: BoxFit.contain,
                  borderRadius: BorderRadius.circular(Dimens.twenty),
                ),
              )
            : Center(
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.5,
                  child: CarouselSlider(
                    options: CarouselOptions(
                      height: Dimens.threeHundred,
                      enlargeCenterPage: true,
                      viewportFraction: 0.86,
                      animateToClosest: true,
                    ),
                    items: imagesList
                        .map(
                          (img) => AppImage.network(
                            img,
                            fit: BoxFit.cover,
                            borderRadius: BorderRadius.circular(Dimens.twenty),
                            width: double.infinity,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
        Positioned(
          top: Dimens.five,
          right: Dimens.five,
          child: IconButton(
            icon: Icon(
              Icons.close_rounded,
              color: Colors.white,
              size: Dimens.twenty,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    ),
  );

  static List<Map<String, dynamic>> userRanking = [
    {'rank': 1, 'image': AssetConstants.oneranking},
    {'rank': 2, 'image': AssetConstants.twoRanking},
    {'rank': 3, 'image': AssetConstants.threeRanking},
    {'rank': 4, 'image': AssetConstants.fourRanking},
    {'rank': 5, 'image': AssetConstants.fiveRanking},
    {'rank': 6, 'image': AssetConstants.sixRanking},
    {'rank': 7, 'image': AssetConstants.sevenRanking},
    {'rank': 8, 'image': AssetConstants.eightRanking},
    {'rank': 9, 'image': AssetConstants.nineRanking},
  ];
  static List<String> userCategories = [
    '👗 Fashion',
    '🏋️‍♂️ Gym',
    '🧘 Wellness',
    '🍔 Food',
    '🎮 Gaming',
    '🎬 Movies',
    '🎤 Events',
    '✈️ Travel',
    '🏞️ Adventure',
    '🛍️ Shopping',
  ];
  static int? timeStampFun(
    List<String> choiceOptions,
    int index,
    int? postedTimeStamp,
  ) {
    var now = DateTime.now();
    if (choiceOptions[index] == TranslatedStrings.last24Hours) {
      postedTimeStamp = now
          .subtract(const Duration(hours: 24))
          .millisecondsSinceEpoch;
    } else if (choiceOptions[index] == TranslatedStrings.last30Days) {
      postedTimeStamp = now
          .subtract(const Duration(days: 30))
          .millisecondsSinceEpoch;
    } else if (choiceOptions[index] == TranslatedStrings.last6Months) {
      postedTimeStamp = now
          .subtract(const Duration(days: 180))
          .millisecondsSinceEpoch;
    } else if (choiceOptions[index] == TranslatedStrings.last7Days) {
      postedTimeStamp = now
          .subtract(const Duration(days: 7))
          .millisecondsSinceEpoch;
    } else if (choiceOptions[index] == TranslatedStrings.allListings) {
      postedTimeStamp = null;
    }
    return postedTimeStamp;
  }

  static String formatPrice(num? price) {
    final value = price ?? 0;

    if (value % 1 != 0) {
      // Not an integer — show two decimal places
      return NumberFormat('#,##0.00').format(value);
    } else {
      // Whole number — show without decimals
      return NumberFormat('#,##0').format(value);
    }
  }

  static Future<Map<String, String>> commonAddressTokenHeader({
    String? token,
  }) async {
    final sessionManager = SessionManager.instance;
    final deviceManager = DeviceInfoManager.instance;

    final results = await Future.wait([
      sessionManager.city(),
      sessionManager.getCountry(),
      sessionManager.getLat(),
      sessionManager.getlng(),
      getIP(),
    ]);
    final city = results[0];
    final country = results[1];
    final latitude = results[2];
    final longitude = results[3];
    final ip = results[4];

    return {
      'city': city.isNotEmpty ? city : 'Mohali',
      'platform': deviceManager.deviceTypeCode,
      'country': country.isNotEmpty ? country : 'India',
      'ipaddress': ip.isNotEmpty ? ip : '0.0.0.0',
      'device': deviceManager.deviceTypeCode,
      'longitude': longitude.isNotEmpty ? longitude : '76.7179',
      'latitude': latitude.isNotEmpty ? latitude : '30.7046',
      'appName': 'Le.offer',
    };
  }

  static Future<Map<String, String>> commonWalletTokenHeader({
    String? token,
  }) async {
    final sessionManager = SessionManager.instance;
    final deviceManager = DeviceInfoManager.instance;

    final results = await Future.wait([
      sessionManager.city(),
      sessionManager.getCountry(),
      sessionManager.getLat(),
      sessionManager.getlng(),
      getIP(),
      sessionManager.getlng(),
    ]);
    final city = results[0];
    final country = results[1];
    final latitude = results[2];
    final longitude = results[3];
    final ip = results[4];
    final lan = results[5];

    return {
      'city': city.isNotEmpty ? city : 'Mohali',
      'platform': deviceManager.deviceTypeCode,
      'country': country.isNotEmpty ? country : 'India',
      'ipaddress': ip.isNotEmpty ? ip : '0.0.0.0/0',
      'device': deviceManager.deviceTypeCode,
      'longitude': longitude.isNotEmpty ? longitude : '76.7179',
      'latitude': latitude.isNotEmpty ? latitude : '30.7046',
      'appName': 'Le.offer',
      if (token != null) 'lan': lan.isNotEmpty ? lan : 'en',
      if (token != null) 'authorization': token,
    };
  }

  static Future<Map<String, String>> commonPayloadForDeviceDetails() async {
    final deviceManager = DeviceInfoManager.instance;
    return {
      'deviceId': deviceManager.deviceId ?? '',
      'deviceMake': deviceManager.deviceMake ?? '',
      'deviceModel': deviceManager.deviceModel ?? '',
      'deviceTypeCode': deviceManager.deviceTypeCode,
      'deviceOs': deviceManager.deviceOs,
      'appVersion': deviceManager.appVersion,
    };
  }

  static Future<void> showAlertDialog(
    BuildContext context,
    String title,
    String message,
    void Function()? onPressed, {
    bool isMassage = false,
    void Function()? onDismiss,
    bool isLogout = false,
    String? firstButtonText,
    String? secondButtonText,
    void Function()? onFirstButtonTap,
    void Function()? onSecondButtonTap,
  }) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        insetPadding: Dimens.edgeInsetsSymmetric(
          horizontal: Dimens.fifteen,
          vertical: Dimens.fifteen,
        ),
        backgroundColor: AppColors.color1A1A1A,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.ten),
        ),
        title: Row(
          children: [
            const Spacer(),
            Text(
              title,
              style: Styles.black16w600.copyWith(color: AppColors.whiteColor),
            ),
            const Spacer(),
            TapHandler(
              onTap: () => Navigator.of(context).pop(),
              child: const Icon(
                Icons.close_rounded,
                color: AppColors.whiteColor,
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: Styles.blackRegular14.copyWith(color: AppColors.color808080),
          textAlign: TextAlign.center,
        ),
        actions: [
          if (isMassage == true) ...[
            CustomButton(
              borderColor: AppColors.transparent,
              height: Dimens.fourtySix,
              width: Dimens.percentWidth(1),
              onTap:
                  onPressed ??
                  () {
                    Navigator.of(context).pop();
                  },
              radius: Dimens.five,
              color: AppColors.primaryColor,
              text: TranslatedStrings.ok,
              textStyle: Styles.whiteSemiBold15.copyWith(
                color: AppColors.blackColor,
              ),
            ),
          ] else ...[
            Row(
              children: [
                CustomButton(
                  height: Dimens.fourtySix,
                  width: Dimens.percentWidth(0.39),
                  onTap:
                      onFirstButtonTap ??
                      () {
                        Navigator.of(context).pop();
                      },
                  radius: Dimens.five,
                  color: AppColors.transparent,
                  borderColor: isLogout
                      ? AppColors.redColor
                      : AppColors.primaryColor,
                  text: firstButtonText ?? TranslatedStrings.yes,
                  textStyle: Styles.primarySemiBold15.copyWith(
                    color: isLogout ? AppColors.redColor : null,
                  ),
                ),
                Dimens.boxWidth5,
                CustomButton(
                  borderColor: AppColors.transparent,
                  height: Dimens.fourtySix,
                  width: Dimens.percentWidth(.39),
                  onTap:
                      onSecondButtonTap ??
                      () {
                        Navigator.of(context).pop();
                      },
                  radius: Dimens.five,
                  color: AppColors.primaryColor,
                  text: secondButtonText ?? TranslatedStrings.yes,
                  textStyle: Styles.whiteSemiBold15.copyWith(
                    color: AppColors.blackColor,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      barrierDismissible: false,
    );
  }

  static Future<void> showErrorDialog(String message) async {
    await showDialog(
      context: kNavigatorKey.currentContext!,
      builder: (context) =>
          AlertDialogBox(title: message, cancelLabel: TranslatedStrings.ok),
    );
  }

  static void copyClipboard(String copy) {
    Clipboard.setData(ClipboardData(text: copy));
  }

  static void showLoader() async {
    if (kNavigatorKey.currentContext == null) return;
    isLoading = true;
    await showDialog(
      useSafeArea: false,
      barrierColor: Colors.transparent,
      context: kNavigatorKey.currentContext!,
      builder: (_) => const LoadingDialog(),
      barrierDismissible: false,
    );
  }

  static List<String> eventTypes = [
    '🎬 Movie',
    '📺 TV Show',
    '🌐 Web Series',
    '🎞️ Short Film',
    '📽️ Documentary',
    '🎤 Concert',
    '🎭 Theatre',
    '🎨 Art Exhibition',
    '🎮 Gaming Event',
    '🎓 Seminar',
    '🧠 Workshop',
    '📚 Book Launch',
    '🧘‍♂️ Wellness Session',
    '🏃‍♂️ Marathon',
    '⚽ Sports Match',
    '🏆 Award Show',
    '🎉 Festival',
    '🎈 Party',
    '🎤 Open Mic',
    '💃 Dance Show',
    '🎧 DJ Night',
    '🎙️ Stand-up Comedy',
    '👩‍💻 Tech Meetup',
    '🎟️ Fan Meet',
    '👶 Kids Show',
    '📸 Photography Walk',
    '🍴 Food Fest',
    '👗 Fashion Show',
  ];
  static void closeLoader() {
    if (isLoading == true && kNavigatorKey.currentContext!.canPop()) {
      isLoading = false;
      kNavigatorKey.currentContext!.pop();
    }
  }

  static void alertDialog({
    required String title,
    required String message,
    required BuildContext context,
    required void Function() onPressed,
    required String submit,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(TranslatedStrings.cancel),
          ),
          TextButton(onPressed: onPressed, child: Text(submit)),
        ],
      ),
    );
  }

  static void showSuccessSnackBar({
    required BuildContext context,
    required String title,
    required String message,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 1),
        backgroundColor: AppColors.greenColor,
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.whiteColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.whiteColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    message,
                    style: const TextStyle(color: AppColors.whiteColor),
                  ),
                ],
              ),
            ),
          ],
        ),
        dismissDirection: DismissDirection.horizontal,
        behavior: SnackBarBehavior.floating,
        margin: Dimens.edgeInsetsSymmetric(vertical: Dimens.twentyFive),
      ),
    );
  }

  static void showErrorSnackBar({
    required String title,
    required String message,
    int? duration,
  }) {
    ScaffoldMessenger.of(kNavigatorKey.currentContext!).showSnackBar(
      SnackBar(
        duration: Duration(seconds: duration ?? 1),
        backgroundColor: AppColors.redColor,
        content: Row(
          children: [
            const Icon(Icons.error, color: AppColors.whiteColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.whiteColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    message,
                    style: const TextStyle(color: AppColors.whiteColor),
                  ),
                ],
              ),
            ),
          ],
        ),
        dismissDirection: DismissDirection.horizontal,
        behavior: SnackBarBehavior.floating,
        margin: Dimens.edgeInsetsSymmetric(vertical: Dimens.twentyFive),
      ),
    );
  }

  static void showSnackBar({
    required BuildContext context,
    required String message,
    Color? color,
    bool isDashboard = false,
    EdgeInsetsGeometry? margin,
    bool isIcon = true,
  }) {
    final snackBar = SnackBar(
      content: Row(
        children: [
          if (isIcon) ...[
            FaIcon(
              color == AppColors.redColor
                  ? FontAwesomeIcons.solidCircleQuestion
                  : FontAwesomeIcons.solidCircleCheck,
              color: color ?? AppColors.whiteColor,
            ),
          ],
          Dimens.boxWidth5,
          Text(
            message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Styles.whiteRegular12.copyWith(color: AppColors.whiteColor),
          ),
        ],
      ),
      backgroundColor: color == AppColors.redColor
          ? AppColors.color202020
          : color ?? AppColors.color202020,
      behavior: SnackBarBehavior.floating,
      margin:
          margin ??
          (isDashboard
              ? Dimens.edgeInsetsSymmetric(
                  vertical: Dimens.twentyFive,
                  horizontal: Dimens.ten,
                )
              : EdgeInsets.only(left: Dimens.ten, right: Dimens.ten)),
      action: SnackBarAction(
        label: TranslatedStrings.dismiss,
        textColor: AppColors.whiteColor,
        onPressed: () {},
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static Future<Map<String, String>> locationHeader() async {
    var position = await getUserCurrentLocation();
    var placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    var place = placemarks.first;
    country = place.country ?? '';
    city = place.locality ?? '';
    var header = <String, String>{
      'longitude': position.longitude.toString(),
      'latitude': position.latitude.toString(),
      'country': place.country ?? '',
      'city': place.locality ?? '',
      'state': place.administrativeArea ?? '',
    };
    return header;
  }

  static Future<void> showFullScreenDialog() async {
    await showDialog(
      context: kNavigatorKey.currentContext!,
      builder: (context) => Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const AppImage.asset(
                    AssetConstants.apple,
                    fit: BoxFit.contain,
                  ),
                  Text(
                    TranslatedStrings.thankYouForShoppingWithLeOffer,
                    style: Styles.blackBold20,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    TranslatedStrings.pleaseWaitWhileWeRedirectYouToMyOrderPage,
                    style: Styles.blackRegular15,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Padding(
              padding: Dimens.edgeInsets16,
              child: CustomButton(
                height: Dimens.fifty,
                width: Dimens.percentHeight(1),
                onTap: () {},
                radius: Dimens.five,
                color: AppColors.greenColor,
                text: TranslatedStrings.goToOrders,
                textStyle: Styles.whiteMedium13,
              ),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    ).timeout(
      const Duration(seconds: 2),
      onTimeout: () {},
      // () => kNavigatorKey.currentContext?.pop()
    );
  }

  /// get user ip address
  static Future<String> getIP() async {
    var ip = '';
    for (var interface in await NetworkInterface.list()) {
      for (var add in interface.addresses) {
        ip = add.address;
      }
    }
    return ip.isNotEmpty ? ip : '0.0.0.0';
  }

  static Future<Position> getUserCurrentLocation() async {
    await Geolocator.requestPermission()
        .then((value) {})
        .onError((error, stackTrace) {});
    return await Geolocator.getCurrentPosition();
  }

  static GeolocatorManager? geolocatorManager;

  static Future<bool> isLocationPermission() async {
    var value = false;
    var isLatLongAvailable = false;
    final sessionManager = SessionManager.instance;

    var lat = await sessionManager.getLat();
    var lng = await sessionManager.getlng();
    isLatLongAvailable = lat.isNotEmpty && lng.isNotEmpty;

    var permission = await geolocatorManager?.checkPermission();

    if (permission == LocationPermission.whileInUse) {
      value = true;
    }

    if (permission == LocationPermission.always) {
      value = true;
    }
    value = value || isLatLongAvailable;

    return value;
  }

  final GeoCodingManager geoCodingManager = GeoCodingManager();

  static Future<void> loadData() async {
    try {
      var permissionGranted = await isLocationPermission();
      if (!permissionGranted) {
        await Geolocator.requestPermission();
      }

      var position = await getUserCurrentLocation();

      var sessionManager = SessionManager.instance
        ..savelat(position.latitude.toString())
        ..savelng(position.longitude.toString());

      var placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        AppLog.info('placemarks: ${placemarks.first}');
        var place = placemarks.first;
        sessionManager.savecity(place.locality ?? '');
        sessionManager.saveState(place.administrativeArea ?? '');
        sessionManager.saveCountry(place.country ?? '');
      }
    } catch (e) {
      AppLog.error('Error loading user data: ${e.toString()}');
    }
  }

  static void hideKeyboard() => FocusManager.instance.primaryFocus?.unfocus();
  static Map<String, String> countries = {
    'Afghanistan': 'https://flagcdn.com/w40/af.png',
    'Albania': 'https://flagcdn.com/w40/al.png',
    'Algeria': 'https://flagcdn.com/w40/dz.png',
    'Andorra': 'https://flagcdn.com/w40/ad.png',
    'Angola': 'https://flagcdn.com/w40/ao.png',
    'Antigua and Barbuda': 'https://flagcdn.com/w40/ag.png',
    'Argentina': 'https://flagcdn.com/w40/ar.png',
    'Armenia': 'https://flagcdn.com/w40/am.png',
    'Australia': 'https://flagcdn.com/w40/au.png',
    'Austria': 'https://flagcdn.com/w40/at.png',
    'Azerbaijan': 'https://flagcdn.com/w40/az.png',
    'Bahamas': 'https://flagcdn.com/w40/bs.png',
    'Bahrain': 'https://flagcdn.com/w40/bh.png',
    'Bangladesh': 'https://flagcdn.com/w40/bd.png',
    'Barbados': 'https://flagcdn.com/w40/bb.png',
    'Belarus': 'https://flagcdn.com/w40/by.png',
    'Belgium': 'https://flagcdn.com/w40/be.png',
    'Belize': 'https://flagcdn.com/w40/bz.png',
    'Benin': 'https://flagcdn.com/w40/bj.png',
    'Bhutan': 'https://flagcdn.com/w40/bt.png',
    'Bolivia': 'https://flagcdn.com/w40/bo.png',
    'Bosnia and Herzegovina': 'https://flagcdn.com/w40/ba.png',
    'Botswana': 'https://flagcdn.com/w40/bw.png',
    'Brazil': 'https://flagcdn.com/w40/br.png',
    'Brunei': 'https://flagcdn.com/w40/bn.png',
    'Bulgaria': 'https://flagcdn.com/w40/bg.png',
    'Burkina Faso': 'https://flagcdn.com/w40/bf.png',
    'Burundi': 'https://flagcdn.com/w40/bi.png',
    'Cabo Verde': 'https://flagcdn.com/w40/cv.png',
    'Cambodia': 'https://flagcdn.com/w40/kh.png',
    'Cameroon': 'https://flagcdn.com/w40/cm.png',
    'Canada': 'https://flagcdn.com/w40/ca.png',
    'Central African Republic': 'https://flagcdn.com/w40/cf.png',
    'Chad': 'https://flagcdn.com/w40/td.png',
    'Chile': 'https://flagcdn.com/w40/cl.png',
    'China': 'https://flagcdn.com/w40/cn.png',
    'Colombia': 'https://flagcdn.com/w40/co.png',
    'Comoros': 'https://flagcdn.com/w40/km.png',
    'Congo (Congo-Brazzaville)': 'https://flagcdn.com/w40/cg.png',
    'Costa Rica': 'https://flagcdn.com/w40/cr.png',
    'Croatia': 'https://flagcdn.com/w40/hr.png',
    'Cuba': 'https://flagcdn.com/w40/cu.png',
    'Cyprus': 'https://flagcdn.com/w40/cy.png',
    'Czech Republic': 'https://flagcdn.com/w40/cz.png',
    'Denmark': 'https://flagcdn.com/w40/dk.png',
    'Djibouti': 'https://flagcdn.com/w40/dj.png',
    'Dominica': 'https://flagcdn.com/w40/dm.png',
    'Dominican Republic': 'https://flagcdn.com/w40/do.png',
    'Ecuador': 'https://flagcdn.com/w40/ec.png',
    'Egypt': 'https://flagcdn.com/w40/eg.png',
    'El Salvador': 'https://flagcdn.com/w40/sv.png',
    'Equatorial Guinea': 'https://flagcdn.com/w40/gq.png',
    'Eritrea': 'https://flagcdn.com/w40/er.png',
    'Estonia': 'https://flagcdn.com/w40/ee.png',
    'Eswatini': 'https://flagcdn.com/w40/sz.png',
    'Ethiopia': 'https://flagcdn.com/w40/et.png',
    'Fiji': 'https://flagcdn.com/w40/fj.png',
    'Finland': 'https://flagcdn.com/w40/fi.png',
    'France': 'https://flagcdn.com/w40/fr.png',
    'Gabon': 'https://flagcdn.com/w40/ga.png',
    'Gambia': 'https://flagcdn.com/w40/gm.png',
    'Georgia': 'https://flagcdn.com/w40/ge.png',
    'Germany': 'https://flagcdn.com/w40/de.png',
    'Ghana': 'https://flagcdn.com/w40/gh.png',
    'Greece': 'https://flagcdn.com/w40/gr.png',
    'Grenada': 'https://flagcdn.com/w40/gd.png',
    'Guatemala': 'https://flagcdn.com/w40/gt.png',
    'Guinea': 'https://flagcdn.com/w40/gn.png',
    'Guinea-Bissau': 'https://flagcdn.com/w40/gw.png',
    'Guyana': 'https://flagcdn.com/w40/gy.png',
    'Haiti': 'https://flagcdn.com/w40/ht.png',
    'Honduras': 'https://flagcdn.com/w40/hn.png',
    'Hungary': 'https://flagcdn.com/w40/hu.png',
    'Iceland': 'https://flagcdn.com/w40/is.png',
    'India': 'https://flagcdn.com/w20/in.png',
    'Indonesia': 'https://flagcdn.com/w40/id.png',
    'Iran': 'https://flagcdn.com/w40/ir.png',
    'Iraq': 'https://flagcdn.com/w40/iq.png',
    'Ireland': 'https://flagcdn.com/w40/ie.png',
    'Israel': 'https://flagcdn.com/w40/il.png',
    'Italy': 'https://flagcdn.com/w40/it.png',
    'Jamaica': 'https://flagcdn.com/w40/jm.png',
    'Japan': 'https://flagcdn.com/w40/jp.png',
    'Jordan': 'https://flagcdn.com/w40/jo.png',
    'Kazakhstan': 'https://flagcdn.com/w40/kz.png',
    'Kenya': 'https://flagcdn.com/w40/ke.png',
    'Kiribati': 'https://flagcdn.com/w40/ki.png',
    'Kuwait': 'https://flagcdn.com/w40/kw.png',
    'Kyrgyzstan': 'https://flagcdn.com/w40/kg.png',
    'Laos': 'https://flagcdn.com/w40/la.png',
    'Latvia': 'https://flagcdn.com/w40/lv.png',
    'Lebanon': 'https://flagcdn.com/w40/lb.png',
    'Lesotho': 'https://flagcdn.com/w40/ls.png',
    'Liberia': 'https://flagcdn.com/w40/lr.png',
    'Libya': 'https://flagcdn.com/w40/ly.png',
    'Liechtenstein': 'https://flagcdn.com/w40/li.png',
    'Lithuania': 'https://flagcdn.com/w40/lt.png',
    'Luxembourg': 'https://flagcdn.com/w40/lu.png',
    'Madagascar': 'https://flagcdn.com/w40/mg.png',
    'Malawi': 'https://flagcdn.com/w40/mw.png',
    'Malaysia': 'https://flagcdn.com/w40/my.png',
    'Maldives': 'https://flagcdn.com/w40/mv.png',
    'Mali': 'https://flagcdn.com/w40/ml.png',
    'Malta': 'https://flagcdn.com/w40/mt.png',
    'Marshall Islands': 'https://flagcdn.com/w40/mh.png',
    'Mauritania': 'https://flagcdn.com/w40/mr.png',
    'Mauritius': 'https://flagcdn.com/w40/mu.png',
    'Mexico': 'https://flagcdn.com/w40/mx.png',
    'Micronesia': 'https://flagcdn.com/w40/fm.png',
    'Moldova': 'https://flagcdn.com/w40/md.png',
    'Monaco': 'https://flagcdn.com/w40/mc.png',
    'Mongolia': 'https://flagcdn.com/w40/mn.png',
    'Montenegro': 'https://flagcdn.com/w40/me.png',
    'Morocco': 'https://flagcdn.com/w40/ma.png',
    'Mozambique': 'https://flagcdn.com/w40/mz.png',
    'Myanmar': 'https://flagcdn.com/w40/mm.png',
    'Namibia': 'https://flagcdn.com/w40/na.png',
    'Nauru': 'https://flagcdn.com/w40/nr.png',
    'Nepal': 'https://flagcdn.com/w40/np.png',
    'Netherlands': 'https://flagcdn.com/w40/nl.png',
    'New Zealand': 'https://flagcdn.com/w40/nz.png',
    'Nicaragua': 'https://flagcdn.com/w40/ni.png',
    'Niger': 'https://flagcdn.com/w40/ne.png',
    'Nigeria': 'https://flagcdn.com/w40/ng.png',
    'North Korea': 'https://flagcdn.com/w40/kp.png',
    'North Macedonia': 'https://flagcdn.com/w40/mk.png',
    'Norway': 'https://flagcdn.com/w40/no.png',
    'Oman': 'https://flagcdn.com/w40/om.png',
    'Pakistan': 'https://flagcdn.com/w40/pk.png',
    'Palau': 'https://flagcdn.com/w40/pw.png',
    'Panama': 'https://flagcdn.com/w40/pa.png',
    'Papua New Guinea': 'https://flagcdn.com/w40/pg.png',
    'Paraguay': 'https://flagcdn.com/w40/py.png',
    'Peru': 'https://flagcdn.com/w40/pe.png',
    'Philippines': 'https://flagcdn.com/w40/ph.png',
    'Poland': 'https://flagcdn.com/w40/pl.png',
    'Portugal': 'https://flagcdn.com/w40/pt.png',
    'Qatar': 'https://flagcdn.com/w40/qa.png',
    'Romania': 'https://flagcdn.com/w40/ro.png',
    'Russia': 'https://flagcdn.com/w40/ru.png',
    'Rwanda': 'https://flagcdn.com/w40/rw.png',
    'Saint Kitts and Nevis': 'https://flagcdn.com/w40/kn.png',
    'Saint Lucia': 'https://flagcdn.com/w40/lc.png',
    'Saint Vincent and the Grenadines': 'https://flagcdn.com/w40/vc.png',
    'Samoa': 'https://flagcdn.com/w40/ws.png',
    'San Marino': 'https://flagcdn.com/w40/sm.png',
    'Sao Tome and Principe': 'https://flagcdn.com/w40/st.png',
    'Saudi Arabia': 'https://flagcdn.com/w40/sa.png',
    'Senegal': 'https://flagcdn.com/w40/sn.png',
    'Serbia': 'https://flagcdn.com/w40/rs.png',
    'Seychelles': 'https://flagcdn.com/w40/sc.png',
    'Sierra Leone': 'https://flagcdn.com/w40/sl.png',
    'Singapore': 'https://flagcdn.com/w40/sg.png',
    'Slovakia': 'https://flagcdn.com/w40/sk.png',
    'Slovenia': 'https://flagcdn.com/w40/si.png',
    'Solomon Islands': 'https://flagcdn.com/w40/sb.png',
    'Somalia': 'https://flagcdn.com/w40/so.png',
    'South Africa': 'https://flagcdn.com/w40/za.png',
    'South Korea': 'https://flagcdn.com/w40/kr.png',
    'South Sudan': 'https://flagcdn.com/w40/ss.png',
    'Spain': 'https://flagcdn.com/w40/es.png',
    'Sri Lanka': 'https://flagcdn.com/w40/lk.png',
    'Sudan': 'https://flagcdn.com/w40/sd.png',
    'Suriname': 'https://flagcdn.com/w40/sr.png',
    'Sweden': 'https://flagcdn.com/w40/se.png',
    'Switzerland': 'https://flagcdn.com/w40/ch.png',
    'Syria': 'https://flagcdn.com/w40/sy.png',
    'Taiwan': 'https://flagcdn.com/w40/tw.png',
    'Tajikistan': 'https://flagcdn.com/w40/tj.png',
    'Tanzania': 'https://flagcdn.com/w40/tz.png',
    'Thailand': 'https://flagcdn.com/w40/th.png',
    'Togo': 'https://flagcdn.com/w40/tg.png',
    'Tonga': 'https://flagcdn.com/w40/to.png',
    'Trinidad and Tobago': 'https://flagcdn.com/w40/tt.png',
    'Tunisia': 'https://flagcdn.com/w40/tn.png',
    'Turkey': 'https://flagcdn.com/w40/tr.png',
    'Turkmenistan': 'https://flagcdn.com/w40/tm.png',
    'Tuvalu': 'https://flagcdn.com/w40/tv.png',
    'Uganda': 'https://flagcdn.com/w40/ug.png',
    'Ukraine': 'https://flagcdn.com/w40/ua.png',
    'United Arab Emirates': 'https://flagcdn.com/w40/ae.png',
    'United Kingdom': 'https://flagcdn.com/w40/gb.png',
    'United States': 'https://flagcdn.com/w40/us.png',
    'Uruguay': 'https://flagcdn.com/w40/uy.png',
    'Uzbekistan': 'https://flagcdn.com/w40/uz.png',
    'Vanuatu': 'https://flagcdn.com/w40/vu.png',
    'Vatican City': 'https://flagcdn.com/w40/va.png',
    'Venezuela': 'https://flagcdn.com/w40/ve.png',
    'Vietnam': 'https://flagcdn.com/w40/vn.png',
    'Yemen': 'https://flagcdn.com/w40/ye.png',
    'Zambia': 'https://flagcdn.com/w40/zm.png',
    'Zimbabwe': 'https://flagcdn.com/w40/zw.png',
  };
  static String getDayWithSuffix(DateTime date) {
    final day = date.day;
    final weekDay = intl.DateFormat('EEE').format(date);
    final month = intl.DateFormat('MMM').format(date);

    if (day >= 11 && day <= 13) return '$weekDay ${day}th $month';
    switch (day % 10) {
      case 1:
        return '$weekDay ${day}st $month';
      case 2:
        return '$weekDay ${day}nd $month';
      case 3:
        return '$weekDay ${day}rd $month';
      default:
        return '$weekDay ${day}th $month';
    }
  }

  static getFormattedDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}min';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${minutes}min';
    }
  }

  static final List<Map<String, String>> popularCities = const [
    {
      'name': 'Trivandrum',
      'image': AssetConstants.trivandrum,
      'lat': '8.5241',
      'lng': '76.9366',
      'postalCode': '695001',
      'state': 'Kerala',
      'country': 'India',
    },
    {
      'name': 'Kochi',
      'image': AssetConstants.kochi,
      'lat': '9.9312',
      'lng': '76.2673',
      'postalCode': '682001',
      'state': 'Kerala',
      'country': 'India',
    },
    {
      'name': 'Bengaluru',
      'image': AssetConstants.bengaluru,
      'lat': '12.9716',
      'lng': '77.5946',
      'postalCode': '560001',
      'state': 'Karnataka',
      'country': 'India',
    },
    {
      'name': 'Mumbai',
      'image': AssetConstants.mumbai,
      'lat': '19.0760',
      'lng': '72.8777',
      'postalCode': '400001',
      'state': 'Maharashtra',
      'country': 'India',
    },
    {
      'name': 'Delhi',
      'image': AssetConstants.delhi,
      'lat': '28.7041',
      'lng': '77.1025',
      'postalCode': '110001',
      'state': 'Delhi',
      'country': 'India',
    },
    {
      'name': 'Kolkata',
      'image': AssetConstants.kolkata,
      'lat': '22.5726',
      'lng': '88.3639',
      'postalCode': '700001',
      'state': 'West Bengal',
      'country': 'India',
    },
    {
      'name': 'Chennai',
      'image': AssetConstants.chennai,
      'lat': '13.0827',
      'lng': '80.2707',
      'postalCode': '600001',
      'state': 'Tamil Nadu',
      'country': 'India',
    },
    {
      'name': 'Chandigarh',
      'image': AssetConstants.chandigarh,
      'lat': '30.7333',
      'lng': '76.7794',
      'postalCode': '160017',
      'state': 'Chandigarh',
      'country': 'India',
    },
    {
      'name': 'Hyderabad',
      'image': AssetConstants.hyderabad,
      'lat': '17.3850',
      'lng': '78.4867',
      'postalCode': '500001',
      'state': 'Telangana',
      'country': 'India',
    },
  ];

  static Map<String, String> languageCodes = {
    'ab': 'Abkhazian',
    'aa': 'Afar',
    'af': 'Afrikaans',
    'ak': 'Akan',
    'sq': 'Albanian',
    'am': 'Amharic',
    'ar': 'Arabic',
    'an': 'Aragonese',
    'hy': 'Armenian',
    'as': 'Assamese',
    'av': 'Avaric',
    'ae': 'Avestan',
    'ay': 'Aymara',
    'az': 'Azerbaijani',
    'bm': 'Bambara',
    'ba': 'Bashkir',
    'eu': 'Basque',
    'be': 'Belarusian',
    'bn': 'Bengali',
    'bh': 'Bihari',
    'bi': 'Bislama',
    'bs': 'Bosnian',
    'br': 'Breton',
    'bg': 'Bulgarian',
    'my': 'Burmese',
    'ca': 'Catalan',
    'ch': 'Chamorro',
    'ce': 'Chechen',
    'ny': 'Chichewa',
    'zh': 'Chinese',
    'cv': 'Chuvash',
    'kw': 'Cornish',
    'co': 'Corsican',
    'cr': 'Cree',
    'hr': 'Croatian',
    'cs': 'Czech',
    'da': 'Danish',
    'dv': 'Divehi',
    'nl': 'Dutch',
    'dz': 'Dzongkha',
    'en': 'English',
    'eo': 'Esperanto',
    'et': 'Estonian',
    'ee': 'Ewe',
    'fo': 'Faroese',
    'fj': 'Fijian',
    'fi': 'Finnish',
    'fr': 'French',
    'ff': 'Fula',
    'gl': 'Galician',
    'ka': 'Georgian',
    'de': 'German',
    'el': 'Greek',
    'gn': 'Guaraní',
    'gu': 'Gujarati',
    'ht': 'Haitian',
    'ha': 'Hausa',
    'he': 'Hebrew',
    'hz': 'Herero',
    'hi': 'Hindi',
    'ho': 'Hiri Motu',
    'hu': 'Hungarian',
    'ia': 'Interlingua',
    'id': 'Indonesian',
    'ie': 'Interlingue',
    'ga': 'Irish',
    'ig': 'Igbo',
    'ik': 'Inupiaq',
    'io': 'Ido',
    'is': 'Icelandic',
    'it': 'Italian',
    'iu': 'Inuktitut',
    'ja': 'Japanese',
    'jv': 'Javanese',
    'kl': 'Kalaallisut',
    'kn': 'Kannada',
    'kr': 'Kanuri',
    'ks': 'Kashmiri',
    'kk': 'Kazakh',
    'km': 'Khmer',
    'ki': 'Kikuyu',
    'rw': 'Kinyarwanda',
    'ky': 'Kyrgyz',
    'kv': 'Komi',
    'kg': 'Kongo',
    'ko': 'Korean',
    'ku': 'Kurdish',
    'kj': 'Kwanyama',
    'lo': 'Lao',
    'la': 'Latin',
    'lv': 'Latvian',
    'li': 'Limburgish',
    'ln': 'Lingala',
    'lt': 'Lithuanian',
    'lu': 'Luba-Katanga',
    'lb': 'Luxembourgish',
    'lg': 'Ganda',
    'mk': 'Macedonian',
    'mg': 'Malagasy',
    'ms': 'Malay',
    'ml': 'Malayalam',
    'mt': 'Maltese',
    'mi': 'Māori',
    'mr': 'Marathi',
    'mh': 'Marshallese',
    'mn': 'Mongolian',
    'na': 'Nauru',
    'nv': 'Navajo',
    'nd': 'North Ndebele',
    'ne': 'Nepali',
    'ng': 'Ndonga',
    'nb': 'Norwegian Bokmål',
    'nn': 'Norwegian Nynorsk',
    'oc': 'Occitan',
    'oj': 'Ojibwe',
    'cu': 'Old Church Slavonic',
    'om': 'Oromo',
    'or': 'Oriya',
    'os': 'Ossetian',
    'pa': 'Panjabi',
    'pi': 'Pāli',
    'fa': 'Persian',
    'pl': 'Polish',
    'ps': 'Pashto',
    'pt': 'Portuguese',
    'qu': 'Quechua',
    'ro': 'Romanian',
    'rm': 'Romansh',
    'rn': 'Kirundi',
    'ru': 'Russian',
    'sa': 'Sanskrit',
    'sc': 'Sardinian',
    'sd': 'Sindhi',
    'se': 'Northern Sami',
    'sm': 'Samoan',
    'sg': 'Sango',
    'sr': 'Serbian',
    'gd': 'Scottish Gaelic',
    'sn': 'Shona',
    'si': 'Sinhala',
    'sk': 'Slovak',
    'sl': 'Slovene',
    'so': 'Somali',
    'st': 'Southern Sotho',
    'es': 'Spanish',
    'su': 'Sundanese',
    'sw': 'Swahili',
    'ss': 'Swati',
    'sv': 'Swedish',
    'ta': 'Tamil',
    'te': 'Telugu',
    'tg': 'Tajik',
    'th': 'Thai',
    'ti': 'Tigrinya',
    'bo': 'Tibetan',
    'tk': 'Turkmen',
    'tl': 'Tagalog',
    'tn': 'Tswana',
    'to': 'Tonga',
    'tr': 'Turkish',
    'ts': 'Tsonga',
    'tt': 'Tatar',
    'tw': 'Twi',
    'ty': 'Tahitian',
    'ug': 'Uyghur',
    'uk': 'Ukrainian',
    'ur': 'Urdu',
    'uz': 'Uzbek',
    've': 'Venda',
    'vi': 'Vietnamese',
    'vo': 'Volapük',
    'wa': 'Walloon',
    'cy': 'Welsh',
    'wo': 'Wolof',
    'fy': 'Western Frisian',
    'xh': 'Xhosa',
    'yi': 'Yiddish',
    'yo': 'Yoruba',
    'za': 'Zhuang',
    'zu': 'Zulu',
  };

  static String getLanguageName(String? code) {
    if (code == null || code.isEmpty) return 'English';
    return languageCodes[code.toLowerCase()] ?? 'English';
  }

  static void closeOpenDialog() {
    _isErrorShowing = false; // Reset the flag after the dialog is dismissed
    if (kNavigatorKey.currentContext!.canPop()) {
      kNavigatorKey.currentContext!.pop();
    }
  }

  /// shows general dialog for entire app
  static void showAppDialog({
    String? message,
    String? titleText,
    bool? isSuccess = false,
    bool? isToShowTitle = true,
    bool? isTwoButtons = false,
    String? positiveButtonText,
    String? negativeButtonText,
    Function()? onPressPositiveButton,
    Function()? onPressNegativeButton,
  }) {
    showDialog(
      context: kNavigatorKey.currentContext!,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: Dimens.borderRadiusAll(Dimens.twelve),
        ),
        backgroundColor: AppColors.whiteColor,
        child: Padding(
          padding: Dimens.edgeInsetsAll(Dimens.fourteen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: TapHandler(
                  onTap: closeOpenDialog,
                  child: AppImage.svg(
                    AssetConstants.apple,
                    height: Dimens.twelve,
                    width: Dimens.twelve,
                  ),
                ),
              ),
              Dimens.boxHeight20,
              if (isToShowTitle == true)
                Text(
                  titleText ?? TranslatedStrings.alert,
                  style: Styles.primary14w600.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              if (message.isNullOrEmpty == false) ...[
                Dimens.boxHeight8,
                Text(
                  message.toString(),
                  style: Styles.primaryMedium14,
                  textAlign: TextAlign.center,
                ),
              ],
              Dimens.boxHeight20,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: CustomButton(
                      width: Dimens.twoHundredFifty,
                      height: Dimens.fourtyFour,
                      radius: Dimens.four,
                      borderColor: AppColors.primaryColor,
                      color: isTwoButtons == true
                          ? AppColors.whiteColor
                          : AppColors.primaryColor,
                      textStyle: Styles.primary14w600.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isTwoButtons == true
                            ? AppColors.primaryColor
                            : AppColors.whiteColor,
                      ),
                      text:
                          positiveButtonText ??
                          (isTwoButtons == true
                              ? TranslatedStrings.yes
                              : TranslatedStrings.ok),
                      onTap: () {
                        closeOpenDialog();
                        if (onPressPositiveButton != null) {
                          onPressPositiveButton.call();
                        }
                      },
                    ),
                  ),
                  if (isTwoButtons == true) ...[
                    Dimens.boxWidth5,
                    Expanded(
                      child: CustomButton(
                        width: Dimens.twoHundredFifty,
                        height: Dimens.fourtyFour,
                        radius: Dimens.four,
                        color: AppColors.primaryColor,
                        text: negativeButtonText ?? TranslatedStrings.no,
                        onTap: () {
                          closeOpenDialog();
                          if (onPressNegativeButton != null) {
                            onPressNegativeButton.call();
                          }
                        },
                        textStyle: Styles.whiteMedium13.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Dimens.boxHeight10,
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  static void eventBottomsheet(
    BuildContext context,
    String title,
    Widget child,
  ) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.color202020,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Dimens.sixteen)),
    ),
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: Dimens.edgeInsets16,
          child: Row(
            children: [
              Text(title, style: Styles.white18w600),
              const Spacer(),
              TapHandler(
                onTap: () {
                  context.pop();
                },
                child: AppImage.svg(
                  AssetConstants.close,
                  height: Dimens.twenty,
                  width: Dimens.twenty,
                  color: AppColors.redColor,
                ),
              ),
            ],
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
            minHeight: MediaQuery.of(context).size.height * 0.3,
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: Dimens.edgeInsets10,
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [child],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  static Future<String?> pickAndCropImage(
    BuildContext context, {
    bool isSells = false,
  }) async {
    final completer = Completer<String?>();
    final imagePicker = ImagePicker();

    await showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.color202020,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext bottomSheetContext) => SafeArea(
        child: Wrap(
          children: [
            Padding(
              padding: Dimens.edgeInsetsAll(Dimens.sixteen),
              child: Row(
                children: [
                  Text(
                    TranslatedStrings.selectImage,
                    style: Styles.white16w400.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  TapHandler(
                    onTap: () {
                      Navigator.pop(bottomSheetContext);
                    },
                    child: AppImage.svg(
                      AssetConstants.close,
                      height: Dimens.twenty,
                      width: Dimens.twenty,
                      color: AppColors.redColor,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: AppImage.svg(
                AssetConstants.camera,
                height: Dimens.twenty,
                width: Dimens.twenty,
                color: AppColors.whiteColor,
              ),
              title: Text(TranslatedStrings.camera, style: Styles.white13w500),
              onTap: () async {
                Navigator.pop(bottomSheetContext);
                try {
                  final croppedImagePath = await _pickAndCropImage(
                    imagePicker,
                    ImageSource.camera,
                    isSells,
                  );
                  completer.complete(croppedImagePath);
                } catch (e) {
                  debugPrint('Camera error: $e');
                  completer.complete(null);
                }
              },
            ),
            ListTile(
              leading: AppImage.svg(
                AssetConstants.gallery,
                height: Dimens.twenty,
                width: Dimens.twenty,
                color: AppColors.whiteColor,
              ),
              title: Text(TranslatedStrings.gallery, style: Styles.white13w500),
              onTap: () async {
                Navigator.pop(bottomSheetContext);
                try {
                  final croppedImagePath = await _pickAndCropImage(
                    imagePicker,
                    ImageSource.gallery,
                    isSells,
                  );
                  completer.complete(croppedImagePath);
                } catch (e) {
                  debugPrint('Gallery error: $e');
                  completer.complete(null);
                }
              },
            ),
          ],
        ),
      ),
    );

    return completer.future;
  }

  static Future<String?> _pickAndCropImage(
    ImagePicker imagePicker,
    ImageSource source, [
    bool isSell = false,
  ]) async {
    try {
      // Check permissions first
      if (source == ImageSource.camera) {
        final status = await Permission.camera.status;
        if (status.isDenied) {
          final result = await Permission.camera.request();
          if (result.isDenied) {
            debugPrint('Camera permission denied');
            return null;
          }
        }
      } else if (source == ImageSource.gallery) {
        final status = await Permission.photos.status;
        if (status.isDenied) {
          final result = await Permission.photos.request();
          if (result.isDenied) {
            debugPrint('Photo library permission denied');
            return null;
          }
        }
      }

      final pickedImage = await imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (pickedImage == null) {
        debugPrint('No image selected.');
        return null;
      }

      // Add delay to prevent UI issues
      await Future.delayed(const Duration(milliseconds: 100));

      // Show custom image cropper
      return null;
      //  return await _showCustomImageCropper(pickedImage.path, isSell);
    } catch (e) {
      debugPrint('Error picking/cropping image: $e');
      if (kNavigatorKey.currentContext != null) {
        showSnackBar(
          context: kNavigatorKey.currentContext!,
          message: 'Failed to process image. Please try again.',
          color: AppColors.redColor,
        );
      }
      return null;
    }
  }

  /// show snackBar
  static void showInSnackBar(
    String message,
    BuildContext context, {
    bool? isSuccessIcon = false,
    Color? backgroundColor,
    Color? foregroundColor,
    Duration? duration,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: backgroundColor ?? Theme.of(context).primaryColor,
        margin: Dimens.edgeInsetsAll(Dimens.ten),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.twelve),
        ),
        behavior: SnackBarBehavior.floating,
        duration: duration ?? const Duration(seconds: 2),
        content: Row(
          children: [
            if (isSuccessIcon == true) ...[
              Icon(Icons.check, color: foregroundColor ?? AppColors.whiteColor),
              Dimens.boxWidth10,
            ],
            Flexible(
              child: Text(
                message,
                style: Styles.primaryMedium14.copyWith(
                  color: foregroundColor ?? AppColors.whiteColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  //Flutter toast message
  static showToastMessage(String msg, {ToastGravity? gravity}) {
    Fluttertoast.showToast(
      msg: msg,
      toastLength: Toast.LENGTH_SHORT,
      gravity: gravity ?? ToastGravity.BOTTOM,
      backgroundColor: AppColors.blackColor,
      textColor: AppColors.whiteColor,
    );
  }

  static bool _isErrorShowing = false;
  static void showAppError({
    BuildContext? context,
    required String message,
    ErrorViewType? errorViewType = ErrorViewType.none,
  }) {
    if (errorViewType == ErrorViewType.none || _isErrorShowing) {
      return; // Do not show if no error type or if an error is already showing
    }

    _isErrorShowing = true; // Set the flag to true when showing an error

    if (errorViewType == ErrorViewType.dialog) {
      showAppDialog(message: message, positiveButtonText: TranslatedStrings.ok);
    } else if (errorViewType == ErrorViewType.snackBar) {
      showInSnackBar(message, context ?? kNavigatorKey.currentContext!);
    } else if (errorViewType == ErrorViewType.toast) {
      showToastMessage(message);
      _isErrorShowing = false; // Reset the flag immediately for toast
    }
  }

  static String formatReviewCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    } else if (count > 0) {
      return '0.${(count / 100).round()}K';
    }
    return '0K';
  }

  static String formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  static String formatRuntime(int? minutes) {
    if (minutes == null || minutes <= 0) return '';
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return '${hours}h${remainingMinutes.toString().padLeft(2, '0')}m';
  }
}
