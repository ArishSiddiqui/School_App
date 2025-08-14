import 'package:flutter/material.dart';

import '../../../../../core/const/color_const.dart';

class QuestionText extends StatelessWidget {
  final String text;
  const QuestionText({required this.text, super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w500,
        color: ColorsConst.textBlack,
      ),
    );
  }
}
