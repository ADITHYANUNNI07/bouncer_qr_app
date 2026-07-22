import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

class DeviceInfoManager {
  static DeviceInfoManager? _instance;
  static DeviceInfoManager get instance {
    _instance ??= DeviceInfoManager._internal();
    return _instance!;
  }

  DeviceInfoManager._internal();

  String? _deviceId;
  String? _deviceMake;
  String? _deviceModel;
  String _deviceTypeCode = 'unknown';
  String _deviceOs = 'unknown';
  String _appVersion = '1.0.0';

  String? get deviceId => _deviceId;
  String? get deviceMake => _deviceMake;
  String? get deviceModel => _deviceModel;
  String get deviceTypeCode => _deviceTypeCode;
  String get deviceOs => _deviceOs;
  String get appVersion => _appVersion;

  Future<void> initialize() async {
    final deviceInfo = DeviceInfoPlugin();
    final packageInfo = await PackageInfo.fromPlatform();

    _appVersion = packageInfo.version;

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      _deviceId = androidInfo.id;
      _deviceMake = androidInfo.manufacturer;
      _deviceModel = androidInfo.model;
      _deviceTypeCode = 'android';
      _deviceOs = 'Android ${androidInfo.version.release}';
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      _deviceId = iosInfo.identifierForVendor;
      _deviceMake = 'Apple';
      _deviceModel = iosInfo.model;
      _deviceTypeCode = 'ios';
      _deviceOs = 'iOS ${iosInfo.systemVersion}';
    }
  }
}
