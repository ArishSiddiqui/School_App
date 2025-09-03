import 'package:can_image/core/custom/custom_button.dart';
import 'package:flutter/material.dart';

import '../../../../../config/navigation/navigator.dart';
import '../../../../../core/const/app_const.dart';
import '../../../../../core/const/color_const.dart';

class DeleteConfirmationDialog extends StatelessWidget {
  final void Function()? onOkTap;
  const DeleteConfirmationDialog({required this.onOkTap, super.key});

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
            "Delete Video",
            style: TextStyle(
              color: ColorsConst.textBlack,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16.0),
          const Text(
            "Are you sure you want to delete this video?",
            style: TextStyle(
              color: ColorsConst.textGrey2,
              fontWeight: FontWeight.w500,
            ),
          ),
          CustomButton(
            name: "Delete",
            onTap: onOkTap,
            // bgColor: ColorsConst.warningRed,
          ),
          const SizedBox(height: 8.0),
          CustomButton(
            name: "Cancel",
            onTap: () => Head.back(),
            // bgColor: ColorsConst.textGrey,
          ),
        ],
      ),
    );
  }
}
