import 'dart:io';
import 'package:flutter/foundation.dart';
import '../AppData/local/constants.dart';

Future<void> getDeviceDetailsForEvents() async {
  try {
    constant.currentAppVersion = '1.0.1';
    if (!kIsWeb && Platform.isAndroid) {
      constant.currentOperatingSystem = 'Android';
      constant.currentDeviceType = 'android';
      constant.currentOsVersion = Platform.operatingSystemVersion;
      constant.currentDeviceName = Platform.localHostname;
    } else {
      constant.currentOperatingSystem = Platform.operatingSystem;
      constant.currentDeviceType = Platform.operatingSystem;
      constant.currentOsVersion = Platform.operatingSystemVersion;
      constant.currentDeviceName = Platform.localHostname;
    }
  } catch (e) {
    debugPrint('Notice populating device details: $e');
  }
}
