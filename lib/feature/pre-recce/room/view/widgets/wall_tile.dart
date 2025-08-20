import 'package:flutter/material.dart';

import '../../../../../core/const/color_const.dart';

class WallTile extends StatelessWidget {
  final String name;
  final void Function()? onTileTap;
  const WallTile({required this.name, this.onTileTap, super.key});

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
                    name,
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: ColorsConst.textDarkBlack,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 30.0,
              width: 30.0,
              decoration: const BoxDecoration(
                color: ColorsConst.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.keyboard_arrow_right_rounded,
                color: ColorsConst.iconGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
