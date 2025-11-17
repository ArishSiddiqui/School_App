import 'package:flutter/material.dart';

import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';

class NoRecordFound extends StatelessWidget {
  final void Function()? onRefresh;
  final String? heading;
  final String? description;
  const NoRecordFound({
    super.key,
    required this.onRefresh,
    this.heading,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            heading ?? "No Data Found",
            style: const TextStyle(
              color: ColorsConst.textDarkBlack,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description ??
                "You don’t have any box assigned in this stock. Please wait for the next update.",
            textAlign: TextAlign.center,
            style: const TextStyle(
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
