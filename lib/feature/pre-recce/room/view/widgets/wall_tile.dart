import 'package:flutter/material.dart';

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
                backgroundColor: isSynced
                    ? ColorsConst.primary.withValues(alpha: 0.125)
                    : ColorsConst.warningRed.withValues(alpha: 0.125),
                minimumSize: const Size(50.0, 50.0),
              ),
              onPressed: isSynced ? onTileTap : onDeleteTap,
              tooltip: isSynced ? null : "Delete",
              icon: Icon(
                isSynced
                    ? Icons.keyboard_arrow_right_rounded
                    : Icons.delete_outline_rounded,
                color: isSynced ? ColorsConst.primary : ColorsConst.warningRed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
