import 'package:can_image/core/custom/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';

class CameraPermissionDialog extends StatelessWidget {
  final List<Permission> notGrantedPermission;
  const CameraPermissionDialog({required this.notGrantedPermission, super.key});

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
            itemCount: notGrantedPermission.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final bool hasGesture =
                  notGrantedPermission[index] == Permission.camera ||
                  notGrantedPermission[index] == Permission.microphone;
              return InkWell(
                onTap: hasGesture
                    ? () async {
                        Head.back();
                        await openAppSettings();
                      }
                    : null,
                child: Row(
                  spacing: 8.0,
                  children: [
                    Expanded(
                      child: Text(
                        "•  ${getCheckMessage(notGrantedPermission[index])}",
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
          CustomButton(name: "Close", onTap: () => Head.back()),
        ],
      ),
    );
  }

  getCheckMessage(Permission check) {
    return switch (check) {
      Permission.camera =>
        "Give camera permission to capture images and videos.",
      Permission.microphone =>
        "Give microphone permission to record audio in videos.",
      _ => "",
    };
  }
}
