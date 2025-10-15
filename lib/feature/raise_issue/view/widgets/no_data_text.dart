import 'package:flutter/material.dart';

import '../../../../core/const/color_const.dart';

class NoDataText extends StatelessWidget {
  final String message;
  const NoDataText(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: const TextStyle(
        fontSize: 16.0,
        fontWeight: FontWeight.w500,
        color: ColorsConst.violet,
      ),
      textAlign: TextAlign.center,
    );
  }
}
