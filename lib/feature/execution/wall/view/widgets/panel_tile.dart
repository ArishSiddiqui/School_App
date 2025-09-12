import 'package:flutter/material.dart';

import '../../../../../core/const/color_const.dart';

class PanelTile extends StatelessWidget {
  final Map<String, dynamic> panel;
  final void Function()? onTileTap;
  const PanelTile({required this.panel, this.onTileTap, super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
                    // panel["objectType"]["name"] ?? "",
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: ColorsConst.textDarkBlack,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
