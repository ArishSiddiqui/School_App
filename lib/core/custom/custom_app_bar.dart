import 'package:can_image/core/const/app_const.dart';
import 'package:flutter/material.dart';

import '../const/asset_const.dart';
import '../const/color_const.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool centerTitle;
  final bool showBackButton;
  final List<Widget>? actions;
  final Color backgroundColor;
  final double elevation;
  final double height;

  const CustomAppBar({
    super.key,
    this.centerTitle = false,
    this.showBackButton = false,
    this.actions,
    this.backgroundColor = ColorsConst.white,
    this.elevation = 0,
    this.height = kToolbarHeight,
  });

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Image.asset(
        AssetImages.canImageLogo,
        width: screenWidth! * 0.3,
        fit: BoxFit.fitWidth,
      ),
      centerTitle: centerTitle,
      automaticallyImplyLeading: showBackButton,
      backgroundColor: backgroundColor,
      elevation: elevation,
      iconTheme: const IconThemeData(color: ColorsConst.iconGrey),
      actions: actions,
    );
  }
}
