import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../../../../core/utils/custom_utils.dart';
import '../presentor/wall_riverpod.dart';
import 'widgets/widgets.dart';

class WallPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> roomData;
  final Map<String, dynamic> wallData;
  const WallPage({required this.roomData, required this.wallData, super.key});

  @override
  ConsumerState<WallPage> createState() => WallPageState();
}

class WallPageState extends ConsumerState<WallPage> {
  final TextEditingController heightController = TextEditingController();
  final TextEditingController widthController = TextEditingController();
  final TextEditingController remarkController = TextEditingController();
  final GlobalKey<FormState> _wallKey = GlobalKey<FormState>();
  List<Map<String, dynamic>> selectedConditions = [];
  @override
  initState() {
    super.initState();
    initialize();
  }

  initialize() {
    heightController.text = widget.wallData["wallHeight"]?.toString() ?? "";
    widthController.text = widget.wallData["wallWidth"]?.toString() ?? "";
    remarkController.text = widget.wallData["wallCondition"];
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
    final bool isSynced = widget.roomData["isSynced"];
    final state = ref.watch(wallProvider);
    final notifier = ref.read(wallProvider.notifier);
    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        actions: isSynced
            ? null
            : [
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: ColorsConst.primary,
                  ),
                  onPressed: () async {
                    if (_wallKey.currentState?.validate() ?? false) {
                      if (state.wallImages.isEmpty) {
                        showCustomSnackBar(
                          message:
                              'Please add at least one image of the wall to proceed.',
                        );
                        return;
                      }
                      final Map<String, dynamic> updatedWall = widget.wallData;
                      updatedWall["wallCondition"] = remarkController.text;
                      updatedWall["wallConditions"] = selectedConditions;
                      updatedWall["wallExecution"] = state.isExecutable;
                      updatedWall["wallPhoto"] = state.wallImages;
                      updatedWall["wallHeight"] = state.height;
                      updatedWall["wallWidth"] = state.width;
                      updatedWall["wallAreaSqft"] = state.area;
                      await notifier.updateWallData(
                        id: updatedWall["mobilewallcode"],
                        wall: updatedWall,
                      );
                    }
                  },
                  child: const Text(
                    "Update",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (_wallKey.currentState?.validate() ?? false) {
            if (state.wallImages.isEmpty) {
              showCustomSnackBar(
                message:
                    'Please add at least one image of the wall to proceed.',
              );
              return;
            }
            final Map<String, dynamic> updatedWall = widget.wallData;
            updatedWall["wallCondition"] = remarkController.text;
            updatedWall["wallExecution"] = state.isExecutable;
            updatedWall["wallPhoto"] = state.wallImages;
            updatedWall["wallHeight"] = state.height;
            updatedWall["wallWidth"] = state.width;
            updatedWall["wallAreaSqft"] = state.area;
            if (!isSynced) {
              await notifier.updateWallData(
                id: updatedWall["mobilewallcode"],
                wall: updatedWall,
              );
            }
            notifier.goToAddObjectPage(
              wallData: updatedWall,
              isSynced: isSynced,
            );
          }
        },
        backgroundColor: ColorsConst.primary,
        foregroundColor: ColorsConst.white,
        icon: const Icon(Icons.arrow_forward_rounded),
        label: Text(
          "${isSynced ? "View" : "Add"} Objects",
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: state.status == ApiStatus.loading
            ? const CustomLoader()
            : Form(
                key: _wallKey,
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    Text(
                      "${widget.wallData["wallDirection"]}",
                      style: const TextStyle(
                        fontSize: 20.0,
                        color: ColorsConst.textDarkBlack,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      "${widget.roomData["roomtype"]["name"]} - ${widget.roomData["roomname"]}",
                      style: const TextStyle(
                        fontSize: 16.0,
                        color: ColorsConst.textBlack,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    const QuestionText(text: "Is Wall Executable"),
                    ExecutableOptions(
                      groupValue: state.isExecutable,
                      onChanged: notifier.updateIsExecutable,
                    ),
                    const SizedBox(height: 8.0),
                    CustomTextField(
                      canEdit: false,
                      onTap: isSynced
                          ? null
                          : () async {
                              final List<Map<String, dynamic>>? result =
                                  await showDialog<List<Map<String, dynamic>>>(
                                    context:
                                        navigatorKey.currentContext ?? context,
                                    barrierDismissible: false,
                                    builder: (context) {
                                      return AlertDialog(
                                        backgroundColor: ColorsConst.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadiusGeometry.circular(
                                                12.0,
                                              ),
                                          side: const BorderSide(
                                            color: ColorsConst.borderGrey,
                                          ),
                                        ),
                                        contentPadding: const EdgeInsets.all(
                                          16.0,
                                        ),
                                        content: SelectWallConditionDialog(
                                          selectedItems: selectedConditions,
                                        ),
                                      );
                                    },
                                  );
                              if (result != null) {
                                selectedConditions = result;
                                final List<String> conditions = result
                                    .map<String>((r) => r["name"])
                                    .toList();
                                remarkController.text = conditions.join(", ");
                              }
                            },
                      label: "Remark",
                      maxLines: 3,
                      controller: remarkController,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return "Required";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16.0),
                    const QuestionText(text: "Wall Photos"),
                    const SizedBox(height: 16.0),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.wallImages.length < 6 && !isSynced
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
                              onTap: notifier.pickImage,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.0),
                                  border: Border.all(
                                    color: ColorsConst.primary.withValues(
                                      alpha: 0.15,
                                    ),
                                  ),
                                  color: ColorsConst.primary.withValues(
                                    alpha: 0.125,
                                  ),
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.image,
                                      color: ColorsConst.primary,
                                    ),
                                    SizedBox(height: 8.0),
                                    Text(
                                      "Add Image",
                                      style: TextStyle(
                                        color: ColorsConst.textGrey2,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.0),
                                border: Border.all(
                                  color: ColorsConst.primary.withValues(
                                    alpha: 0.15,
                                  ),
                                ),
                                image: DecorationImage(
                                  image: FileImage(
                                    File(state.wallImages[index]["imagePath"]),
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
                                            style: IconButton.styleFrom(
                                              backgroundColor: ColorsConst.black
                                                  .withValues(alpha: 0.4),
                                            ),
                                            onPressed: () =>
                                                notifier.deleteImage(index),
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              color: ColorsConst.white,
                                            ),
                                          ),
                                        ),
                                      ],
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
                            controller: heightController,
                            onChanged: (height) => notifier.calculateArea(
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
                            label: "Height",
                            hint: "in",
                          ),
                        ),
                        Expanded(
                          child: CustomTextField(
                            canEdit: !isSynced,
                            controller: widthController,
                            onChanged: (width) => notifier.calculateArea(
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
                            label: "Width",
                            hint: "in",
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
                    RichText(
                      text: TextSpan(
                        children: [
                          const TextSpan(
                            text: 'Area: ',
                            style: TextStyle(
                              color: ColorsConst.textGrey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (state.area != null && state.area! > 0.0) ...[
                            TextSpan(
                              text: "${state.area} sqft",
                              style: const TextStyle(
                                color: ColorsConst.textGrey2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 70.0),
                  ],
                ),
              ),
      ),
    );
  }
}
