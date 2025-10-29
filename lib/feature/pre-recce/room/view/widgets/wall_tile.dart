import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/const/app_const.dart';
import '../../../../../core/const/asset_const.dart';
import '../../../../../core/const/color_const.dart';
import '../../../../../core/utils/custom_utils.dart';
import '../../presentor/room_riverpod.dart';

class WallTile extends StatefulWidget {
  final Map<String, dynamic> wall;
  final bool isSynced;
  final bool isRework;
  final void Function()? onTileTap;
  final void Function()? onDeleteTap;
  final void Function()? onEditDone;
  const WallTile({
    required this.wall,
    required this.isSynced,
    required this.isRework,
    this.onTileTap,
    this.onDeleteTap,
    this.onEditDone,
    super.key,
  });

  @override
  State<WallTile> createState() => _WallTileState();
}

class _WallTileState extends State<WallTile> {
  final ValueNotifier<bool> _editNameNotifier = ValueNotifier<bool>(false);

  final TextEditingController nameController = TextEditingController();
  final TextStyle nameStyle = const TextStyle(
    fontSize: 16.0,
    color: ColorsConst.textDarkBlack,
    fontWeight: FontWeight.w600,
  );

  final OutlineInputBorder borderDeco = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8.0),
    borderSide: const BorderSide(color: ColorsConst.violet, width: 1.0),
  );

  @override
  void initState() {
    super.initState();
    nameController.text = widget.wall["wallDirection"];
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTileTap,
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
        child: ValueListenableBuilder(
          valueListenable: _editNameNotifier,
          builder: (context, editName, _) {
            return Row(
              spacing: 8.0,
              children: [
                if (widget.wall["isCompleted"] ?? false) ...[
                  const Icon(
                    Icons.verified_rounded,
                    color: ColorsConst.coolGreen,
                    size: 22.0,
                  ),
                ],
                SvgPicture.asset(AssetIcons.wall, width: 18.0),
                Expanded(
                  child: editName
                      ? TextFormField(
                          controller: nameController,
                          style: nameStyle,
                          decoration: InputDecoration(
                            isCollapsed: true,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 11.0,
                              horizontal: 15.0,
                            ),
                            hintText: "Enter Wall Name",
                            hintStyle: const TextStyle(
                              color: ColorsConst.textGrey,
                            ),
                            border: borderDeco,
                            enabledBorder: borderDeco,
                            disabledBorder: borderDeco,
                            errorBorder: borderDeco,
                            focusedErrorBorder: borderDeco,
                            focusedBorder: borderDeco,
                          ),
                        )
                      : Text(nameController.text, style: nameStyle),
                ),
                if (widget.isSynced || widget.isRework) ...[
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: ColorsConst.lightPurple,
                      minimumSize: const Size(40.0, 40.0),
                    ),
                    onPressed: widget.onTileTap,
                    icon: const Icon(
                      Icons.keyboard_arrow_right_rounded,
                      color: ColorsConst.violet,
                    ),
                  ),
                ] else ...[
                  Consumer(
                    builder: (context, ref, _) {
                      final notifier = ref.read(roomProvider.notifier);
                      return IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: ColorsConst.lightPurple,
                          minimumSize: const Size(40.0, 40.0),
                        ),
                        onPressed: editName
                            ? () async {
                                if (nameController.text.isEmpty) {
                                  showCustomSnackBar(
                                    message: 'Please enter wall name',
                                  );
                                  return;
                                } else {
                                  _editNameNotifier.value = !editName;
                                  if (nameController.text ==
                                      widget.wall["wallDirection"]) {
                                    return;
                                  }
                                  final String id =
                                      widget.wall["mobilewallcode"];
                                  Map<String, dynamic> updatedWall =
                                      widget.wall;
                                  updatedWall["wallDirection"] =
                                      nameController.text;
                                  await notifier.updateWallName(
                                    id: id,
                                    wall: updatedWall,
                                  );
                                  widget.onEditDone?.call();
                                }
                              }
                            : () => _editNameNotifier.value = !editName,
                        tooltip: editName ? "Done" : "Edit Name",
                        icon: Icon(
                          editName ? Icons.done_rounded : Icons.edit_rounded,
                          color: ColorsConst.violet,
                        ),
                      );
                    },
                  ),
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: ColorsConst.lightPurple,
                      minimumSize: const Size(40.0, 40.0),
                    ),
                    onPressed: widget.onDeleteTap,
                    tooltip: "Delete",
                    icon: const Icon(
                      Icons.delete_rounded,
                      color: ColorsConst.violet,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
