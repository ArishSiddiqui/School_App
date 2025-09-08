import 'package:flutter/material.dart';
import '../const/color_const.dart';

class QuestionText extends StatelessWidget {
  final String text;
  final Widget? sndWidget;

  const QuestionText({required this.text, this.sndWidget, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: ColorsConst.textBlack,
            ),
          ),
        ),
        if (sndWidget != null) ...[sndWidget!],
      ],
    );
  }
}
