import 'package:flutter/material.dart';

import 'color_const.dart';
import 'font_const.dart';

class ThemeConst {
  static ThemeData appTheme = ThemeData(
    fontFamily: FontConst.inter,
    scaffoldBackgroundColor: ColorsConst.white,
    colorScheme: ColorScheme.fromSeed(seedColor: ColorsConst.primary),
    useMaterial3: true,
  );
}
