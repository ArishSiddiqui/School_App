import 'package:flutter/material.dart';

import '../../../../../core/const/color_const.dart';

class UpdatingWallInfo extends StatelessWidget {
  const UpdatingWallInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Saving Data Locally",
            style: TextStyle(
              color: ColorsConst.textDarkBlack,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Please wait while we save your data. Do not press the back button or close the app during this process.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ColorsConst.textBlack,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 24),
          LinearProgressIndicator(color: ColorsConst.indigo),
        ],
      ),
    );
  }
}
