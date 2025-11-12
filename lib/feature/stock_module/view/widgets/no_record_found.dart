import 'package:flutter/material.dart';

import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';

class NoRecordFound extends StatelessWidget {
  final void Function()? onRefresh;
  const NoRecordFound({super.key, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "No Data Found",
            style: TextStyle(
              color: ColorsConst.textDarkBlack,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Looks like you haven’t picked a box yet. Choose one to begin your journey!",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ColorsConst.textBlack,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          CustomButton(name: "Refresh", onTap: onRefresh),
        ],
      ),
    );
  }
}
