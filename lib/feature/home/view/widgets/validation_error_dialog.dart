import 'package:can_image/core/custom/custom_button.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/appChecker/app_checker.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';

class ValidationErrorDialog extends StatelessWidget {
  final List<AppChecks> errors;
  final void Function()? onOkTap;
  const ValidationErrorDialog({required this.errors, this.onOkTap, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: screenWidth! * 0.6,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: lightYellowGradient,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: ColorsConst.warningRed,
          ),
          const SizedBox(height: 8.0),
          const Text(
            "Device Validation Failed",
            style: TextStyle(
              color: ColorsConst.textBlack,
              fontWeight: FontWeight.w600,
            ),
          ),
          ListView.separated(
            separatorBuilder: (_, __) => const SizedBox(height: 8.0),
            padding: const EdgeInsets.symmetric(
              vertical: 16.0,
              horizontal: 6.0,
            ),
            itemCount: errors.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final bool hasGesture =
                  errors[index] == AppChecks.locationPermissionDisabled ||
                  errors[index] == AppChecks.storagePermissionDisabled;
              return InkWell(
                onTap: hasGesture
                    ? () async {
                        final deviceInfo = DeviceInfoPlugin();
                        final androidInfo = await deviceInfo.androidInfo;
                        final int androidSdk = androidInfo.version.sdkInt;
                        print("tapped");
                        Head.back();
                        if (errors[index] ==
                            AppChecks.locationPermissionDisabled) {
                          await Permission.location.request();
                        } else if (errors[index] ==
                            AppChecks.storagePermissionDisabled) {
                          androidSdk < 33
                              ? await Permission.storage.request()
                              : await Permission.manageExternalStorage
                                    .request();
                        }
                      }
                    : null,
                child: Row(
                  spacing: 8.0,
                  children: [
                    Expanded(
                      child: Text(
                        "•  ${getCheckMessage(errors[index])}",
                        style: const TextStyle(
                          color: ColorsConst.textGrey2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (hasGesture) ...[
                      Container(
                        height: 24.0,
                        width: 24.0,
                        decoration: const BoxDecoration(
                          color: ColorsConst.bgGrey,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.keyboard_arrow_right_rounded,
                          color: ColorsConst.iconBlack,
                          size: 18.0,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          CustomButton(name: "Close", onTap: onOkTap),
        ],
      ),
    );
  }

  getCheckMessage(AppChecks check) {
    return switch (check) {
      AppChecks.developerModeEnabled => "Developer Mode is on",
      AppChecks.locationPermissionDisabled => "Location permission not granted",
      AppChecks.mockLocationEnabled => "Mock location detected",
      AppChecks.storagePermissionDisabled => "Storage permission not granted",
      AppChecks.vpnActivated => "VPN is activated",
    };
  }
}
