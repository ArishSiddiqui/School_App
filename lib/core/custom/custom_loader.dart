import 'package:flutter/material.dart';

import '../const/color_const.dart';

class CustomLoader extends StatelessWidget {
  final double size;
  final Color color;
  const CustomLoader({
    this.size = 30.0,
    this.color = ColorsConst.primary,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: size,
        width: size,
        child: CircularProgressIndicator(color: color, strokeWidth: 2.75),
      ),
    );
  }
}
