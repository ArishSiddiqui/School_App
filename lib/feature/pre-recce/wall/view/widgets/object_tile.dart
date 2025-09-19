import 'package:flutter/material.dart';

import '../../../../../core/const/color_const.dart';

class ObjectTile extends StatelessWidget {
  final Map<String, dynamic> object;
  final bool isSynced;
  final void Function()? onDeleteTap;
  final void Function()? onEditTap;
  const ObjectTile({
    required this.object,
    required this.isSynced,
    this.onEditTap,
    this.onDeleteTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ColorsConst.bgGrey,
      padding: const EdgeInsets.all(16.0),
      child: Row(
        spacing: 8.0,
        children: [
          if (object["isCompleted"] ?? false) ...[
            const Icon(
              Icons.verified_rounded,
              color: ColorsConst.coolGreen,
              size: 22.0,
            ),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4.0,
              children: [
                Text(
                  object["objectType"]["name"] ?? "",
                  style: const TextStyle(
                    fontSize: 16.0,
                    color: ColorsConst.textDarkBlack,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (!isSynced) ...[
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: ColorsConst.violet.withValues(alpha: 0.125),
                minimumSize: const Size(50.0, 50.0),
              ),
              onPressed: onEditTap,
              tooltip: "Edit",
              icon: const Icon(Icons.edit_outlined, color: ColorsConst.violet),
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
          ],
        ],
      ),
    );
  }
}
