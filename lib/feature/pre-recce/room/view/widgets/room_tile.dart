import 'package:flutter/material.dart';

import '../../../../../core/const/color_const.dart';

class RoomTile extends StatelessWidget {
  final Map<String, dynamic> room;
  final void Function()? onUploadTap;
  final void Function()? onDeleteTap;
  final void Function()? onEditTap;
  final void Function()? onTileTap;
  const RoomTile({
    required this.room,
    this.onEditTap,
    this.onUploadTap,
    this.onDeleteTap,
    this.onTileTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final String name = "${room["roomtype"]["name"]} - ${room["roomname"]}";
    final bool isSynced = room["isSynced"];
    print(isSynced);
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
            if (isSynced) ...[
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: ColorsConst.primary.withValues(alpha: 0.125),
                  minimumSize: const Size(50.0, 50.0),
                ),
                onPressed: onTileTap,
                icon: const Icon(
                  Icons.keyboard_arrow_right_rounded,
                  color: ColorsConst.primary,
                ),
              ),
            ] else ...[
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: ColorsConst.primary.withValues(alpha: 0.125),
                  minimumSize: const Size(50.0, 50.0),
                ),
                onPressed: onEditTap,
                tooltip: "Edit",
                icon: const Icon(
                  Icons.edit_outlined,
                  color: ColorsConst.primary,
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
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: ColorsConst.coolGreen.withValues(
                    alpha: 0.125,
                  ),
                  minimumSize: const Size(50.0, 50.0),
                ),
                onPressed: onUploadTap,
                tooltip: "Upload",
                icon: const Icon(
                  Icons.file_upload_outlined,
                  color: ColorsConst.coolGreen,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
