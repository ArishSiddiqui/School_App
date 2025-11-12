import 'package:flutter/material.dart';

import '../../../../../core/const/app_const.dart';
import '../../../../../core/const/color_const.dart';
import '../../../../../core/custom/custom_button.dart';
// For screenWidth, etc.

class CustomDeleteDialog extends StatelessWidget {
  final String title;
  final String message;
  final Future<void> Function() onDeleteTap;
  final void Function()? onCancelTap;

  const CustomDeleteDialog({
    super.key,
    required this.title,
    required this.message,

    required this.onDeleteTap,
    this.onCancelTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: screenWidth! * 0.7,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: lightYellowGradient,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.delete_forever_rounded,
            color: ColorsConst.violet,
            size: 40,
          ),
          const SizedBox(height: 8.0),
          Text(
            title,
            style: const TextStyle(
              color: ColorsConst.textBlack,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 12.0),
          Text(
            message,
            style: const TextStyle(
              color: ColorsConst.textGrey2,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: CustomButton(
                  name: "Cancel",
                  onTap: onCancelTap ?? () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  name: "Delete",
                  //gColor: ColorsConst.warningRed,
                  onTap: () async {
                    Navigator.of(context).pop(); // close dialog first
                    await onDeleteTap(); // perform delete
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
