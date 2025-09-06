import 'package:can_image/core/const/app_const.dart';
import 'package:flutter/material.dart';

import '../../config/navigation/navigator.dart';
import '../const/asset_const.dart';
import '../const/color_const.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool showBackButton;
  final List<Widget>? actions;
  final Color backgroundColor;
  final double elevation;
  final double height;

  const CustomAppBar({
    super.key,
    this.title,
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
      title: title != null
          ? Text(
              title!,
              style: const TextStyle(
                fontSize: 20.0,
                fontWeight: FontWeight.bold,
                color: ColorsConst.iconBlack,
              ),
            )
          : Image.asset(
              AssetImages.canImageLogo,
              width: screenWidth! * 0.3,
              fit: BoxFit.fitWidth,
            ),
      centerTitle: title != null,
      leading: showBackButton
          ? IconButton(
              icon: const Icon(
                Icons.keyboard_backspace_rounded,
                color: ColorsConst.iconBlack,
              ),
              onPressed: () => Head.back(),
            )
          : null,
      backgroundColor: backgroundColor,
      elevation: elevation,
      iconTheme: const IconThemeData(color: ColorsConst.iconGrey),
      actions: actions,
    );
  }
}
