import 'package:flutter/material.dart';

import '../../../../../core/const/color_const.dart';

class WallTile extends StatelessWidget {
  final Map<String, dynamic> wall;
  final void Function()? onTileTap;
  final void Function()? onDeleteTap;
  const WallTile({
    required this.wall,
    this.onTileTap,
    this.onDeleteTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTileTap,
      child: Container(
        color: ColorsConst.bgGrey,
        padding: const EdgeInsets.all(16.0),
        child: Row(
          spacing: 8.0,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4.0,
                children: [
                  Text(
                    wall["wallDirection"],
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: ColorsConst.textDarkBlack,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: ColorsConst.warningRed.withValues(
                  alpha: 0.125,
                ),
                minimumSize: const Size(50.0, 50.0),
              ),
              onPressed: onDeleteTap,
              tooltip: "Delete",
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: ColorsConst.warningRed,
              ),
            ),
            // Container(
            //   height: 30.0,
            //   width: 30.0,
            //   decoration: const BoxDecoration(
            //     color: ColorsConst.white,
            //     shape: BoxShape.circle,
            //   ),
            //   child: const Icon(
            //     Icons.keyboard_arrow_right_rounded,
            //     color: ColorsConst.iconGrey,
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
