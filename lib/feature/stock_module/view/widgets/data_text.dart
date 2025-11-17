import 'package:flutter/material.dart';

import '../../../../core/const/color_const.dart';

class DataText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  const DataText(this.text, {super.key, this.style});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 150.0),
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style:
            style ??
            const TextStyle(
              fontSize: 14.0,
              color: ColorsConst.textDarkBlack,
              fontWeight: FontWeight.w500,
            ),
      ),
    );
  }
}
