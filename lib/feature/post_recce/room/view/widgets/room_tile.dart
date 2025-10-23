import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/const/app_const.dart';
import '../../../../../core/const/asset_const.dart';
import '../../../../../core/const/color_const.dart';

class RoomTile extends StatelessWidget {
  final Map<String, dynamic> room;
  final void Function()? onTileTap;
  final void Function()? onUploadTap;
  final void Function()? onShareTap;
  const RoomTile({
    required this.room,
    this.onTileTap,
    this.onUploadTap,
    this.onShareTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final String name = "${room["roomType"]} - ${room["roomName"]}";
    final bool isSynced = room["isSynced"] ?? false;
    final Size size = const Size(40.0, 40.0);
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
          children: [
            SvgPicture.asset(AssetIcons.classRoom, width: 18.0),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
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
            ),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: ColorsConst.lightPurple,
                minimumSize: size,
              ),
              tooltip: isSynced ? null : "Upload",
              onPressed: isSynced ? onTileTap : onUploadTap,
              icon: Icon(
                isSynced
                    ? Icons.keyboard_arrow_right_rounded
                    : Icons.file_upload_outlined,
                color: ColorsConst.violet,
              ),
            ),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: ColorsConst.lightPurple,
                minimumSize: size,
              ),
              tooltip: "Share",
              onPressed: onShareTap,
              icon: const Icon(Icons.share, color: ColorsConst.violet),
            ),
          ],
        ),
      ),
    );
  }
}
