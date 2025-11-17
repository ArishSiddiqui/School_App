import 'package:flutter/material.dart';

import '../../../../core/const/color_const.dart';

class HeadingText extends StatelessWidget {
  final String text;
  const HeadingText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 150.0),
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 15.0,
          color: ColorsConst.textDarkBlack,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
