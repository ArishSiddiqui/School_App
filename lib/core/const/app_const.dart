import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Declare variables that can globally used through out the App.

final GlobalKey<ScaffoldMessengerState> messangerKey =
    GlobalKey<ScaffoldMessengerState>();

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

enum ApiStatus { initial, loading, success, error }

double? screenHeight;
double? pendingScreenHeight;
double? screenWidth;

const String userBox = "userBox";
const String preRecceProjectBox = "preRecceProjectBox";
const String preReccePlanBox = "preReccePlanBox";
const String preRecceWallBox = "preRecceWallBox";
const String preRecceRoomBox = "preRecceRoomBox";
const String preRecceObjectBox = "preRecceObjectBox";
const String userLanguage = "userLanguage";
const String tempUserID = "12";

class AppConst {
  AppConst._();

  static late final String _baseUrl;
  static late final String _deviceID;
  // static late final String _imgBaseUrl;

  //! Getter of Application
  static String get baseUrl => _baseUrl;
  static String get deviceID => _deviceID;
  // static String get imgBaseUrl => _imgBaseUrl;

  static Future<void> init() async {
    await dotenv.load(fileName: ".env");
    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      _deviceID = androidInfo.version.sdkInt < 29
          ? androidInfo.fingerprint
          : androidInfo.id;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      _deviceID = iosInfo.identifierForVendor ?? "";
    }
    final envBaseUrl = dotenv.env['BASE_URL'];
    // final envImgBaseUrl = dotenv.env['IMG_BASE_URL'];

    if (envBaseUrl == null || envBaseUrl.isEmpty) {
      throw Exception("BASE_URL is not defined in .env file");
    }
    // else if (envImgBaseUrl == null || envImgBaseUrl.isEmpty) {
    //   throw Exception("IMG_BASE_URL is not defined in .env file");
    // }

    _baseUrl = envBaseUrl;
    // _imgBaseUrl = envImgBaseUrl;
  }
}
