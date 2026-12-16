import 'package:flutter/foundation.dart';

class Constant {
  String userToken = '';
  String userId = '';
  String userName = '';
  String userEmail = '';
  String userPhone = '';
  String userProfilePic = '';
  String userFcmToken = '';

  int activeBusinessId = 1;
  String businessName = 'My Business';
  String businessState = 'Maharashtra';
  String businessStateCode = '27';

  bool isTablet = false;
  bool isLoggedIn = false;
  bool isSkippedLogIn = false;

  // Cross-tab refresh dirty flags checked by BottomNavScreen
  bool isHomeChanged = false;
  bool isInvoicesChanged = false;
  bool isCustomersChanged = false;
  bool isBusinessChanged = false;

  String currentDeviceId = '';
  String currentOsVersion = '';
  String currentAppVersion = '';
  String currentDeviceName = '';
  String currentDeviceType = '';
  String currentFcmToken = '';
  String currentOperatingSystem = '';

  ValueNotifier<int> badgeCount = ValueNotifier<int>(0);

  void resetSession() {
    userToken = '';
    userId = '';
    userName = '';
    userEmail = '';
    userPhone = '';
    userProfilePic = '';
    userFcmToken = '';
    activeBusinessId = 1;
    businessName = 'My Business';
    businessState = 'Maharashtra';
    businessStateCode = '27';
    isLoggedIn = false;
    isSkippedLogIn = false;
    isHomeChanged = false;
    isInvoicesChanged = false;
    isCustomersChanged = false;
    isBusinessChanged = false;
    badgeCount.value = 0;
  }
}

Constant constant = Constant();
