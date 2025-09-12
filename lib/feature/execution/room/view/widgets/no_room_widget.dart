import 'package:flutter/material.dart';

import '../../../../../core/const/asset_const.dart';
// import '../../../../../core/const/color_const.dart';

class NoRoomWidget extends StatelessWidget {
  const NoRoomWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Column(
          children: [
            const SizedBox(height: 24),
            const Text(
              "No rooms Found.",
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            // const Text(
            //   "Please add a room to continue",
            //   style: TextStyle(
            //     fontSize: 18.0,
            //     fontWeight: FontWeight.w500,
            //     color: ColorsConst.violet,
            //   ),
            //   textAlign: TextAlign.center,
            // ),
            const Spacer(),
            Image.asset(AssetImages.room, width: 300, height: 300),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
