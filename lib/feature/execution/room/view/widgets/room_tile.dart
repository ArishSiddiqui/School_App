import 'package:flutter/material.dart';

import '../../../../../core/const/color_const.dart';

class RoomTile extends StatelessWidget {
  final Map<String, dynamic> room;
  final void Function()? onTileTap;
  const RoomTile({required this.room, this.onTileTap, super.key});

  @override
  Widget build(BuildContext context) {
    // final String name = "${room["roomtype"]["name"]} - ${room["roomname"]}";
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
                    "name",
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
                backgroundColor: ColorsConst.violet.withValues(alpha: 0.125),
                minimumSize: const Size(50.0, 50.0),
              ),
              onPressed: onTileTap,
              icon: const Icon(
                Icons.keyboard_arrow_right_rounded,
                color: ColorsConst.violet,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
