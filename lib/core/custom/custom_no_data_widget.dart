import 'package:flutter/material.dart';

import '../const/color_const.dart';

class CustomNoDataWidget extends StatelessWidget {
  final String heading;
  final String message;
  const CustomNoDataWidget({
    required this.heading,
    this.message = "",
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            heading,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ColorsConst.black,
              fontSize: 20.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (message.isNotEmpty) ...[
            const SizedBox(height: 12.0),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ColorsConst.textGrey2,
                fontSize: 16.0,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
