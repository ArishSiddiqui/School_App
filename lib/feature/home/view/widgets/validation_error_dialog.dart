import 'package:can_image/core/custom/custom_button.dart';
import 'package:flutter/material.dart';

import '../../../../core/appChecker/app_checker.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';

class ValidationErrorDialog extends StatelessWidget {
  final List<AppChecks> errors;
  final void Function()? onOkTap;
  const ValidationErrorDialog({required this.errors, this.onOkTap, super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: screenWidth! * 0.6,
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
          ListView.builder(
            padding: const EdgeInsets.symmetric(
              vertical: 16.0,
              horizontal: 6.0,
            ),
            itemCount: errors.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) => Text(
              "•  ${getCheckMessage(errors[index])}",
              style: const TextStyle(
                color: ColorsConst.textGrey2,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          CustomButton(name: "OK", onTap: onOkTap),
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
