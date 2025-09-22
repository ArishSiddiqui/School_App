import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../const/app_const.dart';

enum AppChecks {
  developerModeEnabled,
  mockLocationEnabled,
  vpnActivated,
  locationPermissionDisabled,
  storagePermissionDisabled,
}

class DeviceChecksService {
  static Stream<List<AppChecks>> startMonitoring({
    Duration interval = const Duration(minutes: 1),
  }) {
    return Stream.periodic(interval).asyncMap((_) => _runChecks());
  }

  static const MethodChannel _channel = MethodChannel("app_checks");

  static Future<List<AppChecks>> _runChecks() async {
    List<AppChecks> validationList = <AppChecks>[];
    bool developerMode = false;
    bool mockLocation = false;
    bool vpnActive = false;
    bool locationPermission = false;
    bool storagePermission = false;

    // Developer Mode
    if (Platform.isAndroid) {
      try {
        developerMode =
            await _channel.invokeMethod<bool>("isDeveloperMode") ?? false;
        if (developerMode) {
          validationList.add(AppChecks.developerModeEnabled);
        }
      } catch (_) {}
    }

    // Location Permission
    locationPermission = await Permission.location.isGranted;
    if (!locationPermission) {
      validationList.add(AppChecks.locationPermissionDisabled);
    }

    // Storage Permission
    storagePermission = AppConst.androidSDK <= 29
        ? await Permission.storage.isGranted
        : await Permission.manageExternalStorage.isGranted;
    if (!storagePermission) {
      validationList.add(AppChecks.storagePermissionDisabled);
    }

    // Mock Location
    if (Platform.isAndroid && locationPermission) {
      try {
        mockLocation =
            await _channel.invokeMethod<bool>("isMockLocationOn") ?? false;
        if (mockLocation) {
          validationList.add(AppChecks.mockLocationEnabled);
        }
      } catch (_) {}
    }

    // VPN Detection
    final connections = await Connectivity().checkConnectivity();
    vpnActive = connections.contains(ConnectivityResult.vpn);
    if (vpnActive) {
      validationList.add(AppChecks.vpnActivated);
    }

    return validationList;
  }
}
