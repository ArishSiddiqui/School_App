import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/asset_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../../../../core/logManager/log_manager.dart';
import '../../../../core/utils/custom_utils.dart';
import '../presentor/wall_riverpod.dart';
import 'widgets/widgets.dart';

class WallPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> roomData;
  final Map<String, dynamic> wallData;
  final String folderAppendedPath;
  const WallPage({
    required this.roomData,
    required this.wallData,
    required this.folderAppendedPath,
    super.key,
  });

  @override
  ConsumerState<WallPage> createState() => WallPageState();
}

class WallPageState extends ConsumerState<WallPage> {
  final TextEditingController heightController = TextEditingController();
  final TextEditingController widthController = TextEditingController();
  final TextEditingController remarkController = TextEditingController();
  final TextEditingController wireLengthController = TextEditingController();
  final GlobalKey<FormState> _wallKey = GlobalKey<FormState>();
  List<Map<String, dynamic>> selectedConditions = [];
  late String folderAppendedPath;
  @override
  initState() {
    super.initState();
    initialize();
  }

  initialize() {
    folderAppendedPath =
        "${widget.folderAppendedPath}/${widget.wallData["mobilewallcode"]}";
    heightController.text = widget.wallData["wallHeight"]?.toString() ?? "";
    widthController.text = widget.wallData["wallWidth"]?.toString() ?? "";
    remarkController.text = widget.wallData["wallCondition"];
    wireLengthController.text = (widget.wallData["wireLength"] ?? "").isEmpty
        ? "0"
        : widget.wallData["wireLength"] ?? "0";
    selectedConditions = (widget.wallData["wallConditions"] as List? ?? [])
        .map<Map<String, dynamic>>((c) => Map<String, dynamic>.from(c))
        .toList();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final notifier = ref.read(wallProvider.notifier);
      await notifier.getWallData(wallID: widget.wallData["mobilewallcode"]);
    });
  }

  @override
  void dispose() {
    super.dispose();
    heightController.dispose();
    widthController.dispose();
    remarkController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // CustomLogger.pP(widget.wallData);
    final bool isSynced = widget.roomData["isSynced"];
    final state = ref.watch(wallProvider);
    final notifier = ref.read(wallProvider.notifier);
    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        title: "Edit ${widget.wallData["wallDirection"]} Wall",
        // actions: isSynced
        //     ? null
        //     : [
        //         IconButton(
        //           onPressed: () async {
        //             if (_wallKey.currentState?.validate() ?? false) {
        //               if (state.wallImages.isEmpty) {
        //                 showCustomSnackBar(
        //                   message:
        //                       'Please add at least one image of the wall to proceed.',
        //                 );
        //                 return;
        //               }
        //               final Map<String, dynamic> updatedWall = widget.wallData;
        //               updatedWall["wallCondition"] = remarkController.text;
        //               updatedWall["wireLength"] = wireLengthController.text;
        //               updatedWall["wallConditions"] = selectedConditions;
        //               updatedWall["wallExecution"] = state.isExecutable;
        //               updatedWall["wallPhoto"] = state.wallImages;
        //               updatedWall["wallHeight"] = state.height;
        //               updatedWall["wallWidth"] = state.width;
        //               updatedWall["wallAreaSqft"] = state.area;
        //               if (!isSynced) {
        //                 LogManager.traceEvent(
        //                   gesture,
        //                   "User updated wall data partially on Wall Page.",
        //                 );
        //                 await notifier.updateWallData(
        //                   id: updatedWall["mobilewallcode"],
        //                   wall: updatedWall,
        //                 );
        //               }
        //               notifier.goToAddObjectPage(
        //                 wallData: updatedWall,
        //                 isSynced: isSynced,
        //                 folderAppendedPath: folderAppendedPath,
        //               );
        //             }
        //           },
        //           icon: const Icon(Icons.add, color: ColorsConst.violet),
        //           tooltip: "${isSynced ? "View" : "Add"} Obstacle",
        //         ),
        //       ],
      ),
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: () async {
      //     if (_wallKey.currentState?.validate() ?? false) {
      //       if (state.wallImages.isEmpty) {
      //         showCustomSnackBar(
      //           message:
      //               'Please add at least one image of the wall to proceed.',
      //         );
      //         return;
      //       }
      //       final Map<String, dynamic> updatedWall = widget.wallData;
      //       updatedWall["wallCondition"] = remarkController.text;
      //       updatedWall["wireLength"] = wireLengthController.text;
      //       updatedWall["wallConditions"] = selectedConditions;
      //       updatedWall["wallExecution"] = state.isExecutable;
      //       updatedWall["wallPhoto"] = state.wallImages;
      //       updatedWall["wallHeight"] = state.height;
      //       updatedWall["wallWidth"] = state.width;
      //       updatedWall["wallAreaSqft"] = state.area;
      //       if (!isSynced) {
      //         await notifier.updateWallData(
      //           id: updatedWall["mobilewallcode"],
      //           wall: updatedWall,
      //         );
      //       }
      //     }
      //   },
      //   backgroundColor: ColorsConst.violet,
      //   foregroundColor: ColorsConst.white,
      //   icon: const Icon(Icons.sync_rounded),
      //   label: const Text(
      //     "Update",
      //     style: TextStyle(fontWeight: FontWeight.w600),
      //   ),
      // ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          child: state.status == ApiStatus.loading
              ? const CustomLoader()
              : Form(
                  key: _wallKey,
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.all(16.0),
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16.0),
                                border: const Border(
                                  bottom: BorderSide(
                                    color: ColorsConst.purple,
                                    width: 2.0,
                                  ),
                                ),
                                color: ColorsConst.lightPurple,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          "${widget.wallData["wallDirection"]}",
                                          style: const TextStyle(
                                            fontSize: 20.0,
                                            color: ColorsConst.textDarkBlack,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      SvgPicture.asset(AssetIcons.wall),
                                    ],
                                  ),
                                  const SizedBox(height: 8.0),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          "${widget.roomData["roomtype"]["name"]} - ${widget.roomData["roomname"]}",
                                          style: const TextStyle(
                                            fontSize: 16.0,
                                            color: ColorsConst.textBlack,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      SvgPicture.asset(AssetIcons.classRoom),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16.0),
                            QuestionText(
                              text: "Is Wall Executable?",
                              sndWidget: SvgPicture.asset(AssetIcons.execution),
                            ),
                            ExecutableOptions(
                              groupValue: state.isExecutable,
                              isSynced: isSynced,
                              onChanged: notifier.updateIsExecutable,
                            ),
                            const SizedBox(height: 8.0),
                            CustomTextField(
                              canEdit: false,
                              onTap: isSynced
                                  ? null
                                  : () async {
                                      final List<Map<String, dynamic>>? result =
                                          await showDialog<
                                            List<Map<String, dynamic>>
                                          >(
                                            context:
                                                navigatorKey.currentContext ??
                                                context,
                                            barrierDismissible: false,
                                            builder: (context) {
                                              return AlertDialog(
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        12.0,
                                                      ),
                                                ),
                                                contentPadding: EdgeInsets.zero,
                                                content:
                                                    SelectWallConditionDialog(
                                                      selectedItems:
                                                          selectedConditions,
                                                    ),
                                              );
                                            },
                                          );
                                      if (result != null) {
                                        selectedConditions = result;
                                        final List<String> conditions = result
                                            .map<String>((r) => r["name"])
                                            .toList();
                                        remarkController.text = conditions.join(
                                          ", ",
                                        );
                                      }
                                    },
                              label: "Wall Condition",
                              maxLines: 3,
                              controller: remarkController,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              onChanged: (val) {
                                print("New val: $val");
                              },
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return "Required";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16.0),
                            CustomTextField(
                              label: "Length of wire (meter)",
                              canEdit: !isSynced,
                              controller: wireLengthController,
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 16.0),
                            QuestionText(
                              text: "Wall Photos",
                              sndWidget: SvgPicture.asset(AssetIcons.images),
                            ),
                            const SizedBox(height: 16.0),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount:
                                  state.wallImages.length < 6 && !isSynced
                                  ? state.wallImages.length + 1
                                  : state.wallImages.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 4.0,
                                    mainAxisSpacing: 4.0,
                                  ),
                              itemBuilder: (context, index) =>
                                  state.wallImages.length < 6 &&
                                      index == state.wallImages.length
                                  ? GestureDetector(
                                      onTap: () => notifier.pickImage(
                                        folderAppendedPath: folderAppendedPath,
                                      ),
                                      child: DottedBorder(
                                        radius: const Radius.circular(8.0),
                                        borderType: BorderType.RRect,
                                        strokeWidth: 0.5,
                                        color: ColorsConst.purple,
                                        dashPattern: const [8, 2],
                                        child: Container(
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              8.0,
                                            ),
                                            color: ColorsConst.lightPurple,
                                          ),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.add,
                                                color: ColorsConst.violet
                                                    .withValues(alpha: 0.5),
                                              ),
                                              Text(
                                                "Add Photo",
                                                style: TextStyle(
                                                  color: ColorsConst.violet
                                                      .withValues(alpha: 0.5),
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    )
                                  : GestureDetector(
                                      onTap: () => notifier.goToImageViewerPage(
                                        state.wallImages[index]["imagePath"],
                                      ),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8.0,
                                          ),
                                          border: Border.all(
                                            color: ColorsConst.violet
                                                .withValues(alpha: 0.15),
                                          ),
                                          image: DecorationImage(
                                            image: FileImage(
                                              File(
                                                state
                                                    .wallImages[index]["imagePath"],
                                              ),
                                            ),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        child: isSynced
                                            ? null
                                            : Stack(
                                                children: [
                                                  Positioned(
                                                    right: 0.0,
                                                    child: IconButton(
                                                      style:
                                                          IconButton.styleFrom(
                                                            backgroundColor:
                                                                ColorsConst
                                                                    .black
                                                                    .withValues(
                                                                      alpha:
                                                                          0.4,
                                                                    ),
                                                          ),
                                                      onPressed: () => notifier
                                                          .deleteImage(index),
                                                      icon: const Icon(
                                                        Icons
                                                            .delete_outline_rounded,
                                                        color:
                                                            ColorsConst.white,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 16.0),
                            Row(
                              spacing: 16.0,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    canEdit: !isSynced,
                                    controller: widthController,
                                    onChanged: (width) =>
                                        notifier.calculateArea(
                                          width: width,
                                          height: heightController.text,
                                        ),
                                    keyboardType: TextInputType.number,
                                    validator: (val) {
                                      if (val == null || val.isEmpty) {
                                        return "Required";
                                      }
                                      return null;
                                    },
                                    label: "Width (inch)",
                                    hint: "in",
                                  ),
                                ),
                                Expanded(
                                  child: CustomTextField(
                                    canEdit: !isSynced,
                                    controller: heightController,
                                    onChanged: (height) =>
                                        notifier.calculateArea(
                                          height: height,
                                          width: widthController.text,
                                        ),
                                    keyboardType: TextInputType.number,
                                    validator: (val) {
                                      if (val == null || val.isEmpty) {
                                        return "Required";
                                      }
                                      return null;
                                    },
                                    label: "Height (inch)",
                                    hint: "in",
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Area:',
                                  style: TextStyle(
                                    color: ColorsConst.iconBlack,
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (state.area != null &&
                                    state.area! > 0.0) ...[
                                  Text(
                                    "${state.area} Sq. Ft",
                                    style: const TextStyle(
                                      color: ColorsConst.violet,
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 8.0),
                          ],
                        ),
                      ),
                      if (!isSynced) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12.0,
                            horizontal: 16.0,
                          ),
                          child: Row(
                            spacing: 12.0,
                            children: [
                              Expanded(
                                child: CustomButton(
                                  name: "Add Obstacle",
                                  variant: ButtonVariant.outlined,
                                  disable: state.savingDataLocally,
                                  onTap: isSynced
                                      ? null
                                      : () async {
                                          if (_wallKey.currentState
                                                  ?.validate() ??
                                              false) {
                                            if (state.wallImages.isEmpty) {
                                              showCustomSnackBar(
                                                message:
                                                    'Please add at least one image of the wall to proceed.',
                                              );
                                              return;
                                            }
                                            final Map<String, dynamic>
                                            updatedWall = widget.wallData;
                                            updatedWall["wallCondition"] =
                                                remarkController.text;
                                            updatedWall["wireLength"] =
                                                wireLengthController.text;
                                            updatedWall["wallConditions"] =
                                                selectedConditions;
                                            updatedWall["wallExecution"] =
                                                state.isExecutable;
                                            updatedWall["wallPhoto"] =
                                                state.wallImages;
                                            updatedWall["wallHeight"] =
                                                state.height;
                                            updatedWall["wallWidth"] =
                                                state.width;
                                            updatedWall["wallAreaSqft"] =
                                                state.area;
                                            if (!isSynced) {
                                              LogManager.traceEvent(
                                                gesture,
                                                "User updated wall data partially on Wall Page.",
                                              );
                                              await notifier.updateWallData(
                                                id: updatedWall["mobilewallcode"],
                                                wall: updatedWall,
                                              );
                                            }
                                            notifier.goToAddObjectPage(
                                              wallData: updatedWall,
                                              isSynced: isSynced,
                                              folderAppendedPath:
                                                  folderAppendedPath,
                                            );
                                          }
                                        },
                                ),
                              ),
                              Expanded(
                                child: CustomButton(
                                  name: "Update",
                                  disable: state.savingDataLocally,
                                  onTap: () async {
                                    if (_wallKey.currentState?.validate() ??
                                        false) {
                                      if (state.wallImages.isEmpty) {
                                        showCustomSnackBar(
                                          message:
                                              'Please add at least one image of the wall to proceed.',
                                        );
                                        return;
                                      }
                                      final Map<String, dynamic> updatedWall =
                                          widget.wallData;
                                      updatedWall["wallCondition"] =
                                          remarkController.text;
                                      updatedWall["wireLength"] =
                                          wireLengthController.text;
                                      updatedWall["wallConditions"] =
                                          selectedConditions;
                                      updatedWall["wallExecution"] =
                                          state.isExecutable;
                                      updatedWall["wallPhoto"] =
                                          state.wallImages;
                                      updatedWall["wallHeight"] = state.height;
                                      updatedWall["wallWidth"] = state.width;
                                      updatedWall["wallAreaSqft"] = state.area;
                                      if (!isSynced) {
                                        await notifier.updateWallData(
                                          id: updatedWall["mobilewallcode"],
                                          wall: updatedWall,
                                        );
                                      }
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
