import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/const/app_const.dart';
import '../../../../../core/const/asset_const.dart';
import '../../../../../core/const/color_const.dart';

class WallTile extends StatelessWidget {
  final Map<String, dynamic> wall;
  final bool isSynced;
  final void Function()? onTileTap;
  final void Function()? onDeleteTap;
  const WallTile({
    required this.wall,
    required this.isSynced,
    this.onTileTap,
    this.onDeleteTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTileTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        decoration: BoxDecoration(
          gradient: lightYellowGradient,
          border: const Border(
            bottom: BorderSide(width: 2.0, color: ColorsConst.purple),
            top: BorderSide(width: 0.5, color: ColorsConst.purple),
            left: BorderSide(width: 0.5, color: ColorsConst.purple),
            right: BorderSide(width: 0.5, color: ColorsConst.purple),
          ),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Row(
          spacing: 8.0,
          children: [
            if (wall["isCompleted"] ?? false) ...[
              const Icon(
                Icons.verified_rounded,
                color: ColorsConst.coolGreen,
                size: 22.0,
              ),
            ],
            SvgPicture.asset(AssetIcons.wall, width: 18.0),
            Expanded(
              child: Text(
                wall["wallDirection"],
                style: const TextStyle(
                  fontSize: 16.0,
                  color: ColorsConst.textDarkBlack,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: ColorsConst.lightPurple,
                minimumSize: const Size(40.0, 40.0),
              ),
              onPressed: isSynced ? onTileTap : onDeleteTap,
              tooltip: isSynced ? null : "Delete",
              icon: Icon(
                isSynced
                    ? Icons.keyboard_arrow_right_rounded
                    : Icons.delete_rounded,
                color: ColorsConst.violet,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
