import 'dart:io';

import 'package:can_image/core/extensions/custom_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../config/navigation/navigator.dart';
import '../../../../../core/const/app_const.dart';
import '../../../../../core/const/color_const.dart';
import '../../../../../core/custom/custom.dart';
import '../../../../../core/utils/custom_utils.dart';
import '../../presentor/wall_riverpod.dart';
import 'widgets.dart';

class AddObjectForm extends StatefulWidget {
  final Map<String, dynamic> wallData;
  final double wallHeight;
  final double wallWidth;
  final Map<String, dynamic>? objectData;
  const AddObjectForm({
    required this.wallData,
    required this.wallHeight,
    required this.wallWidth,
    this.objectData,
    super.key,
  });

  @override
  State<AddObjectForm> createState() => _AddObjectFormState();
}

class _AddObjectFormState extends State<AddObjectForm> {
  final TextEditingController objectNameController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController widthController = TextEditingController();
  final TextEditingController topController = TextEditingController();
  final TextEditingController bottomController = TextEditingController();
  final TextEditingController rightController = TextEditingController();
  final TextEditingController leftController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ValueNotifier<String?> objectTypeNotifier = ValueNotifier<String?>(
    null,
  );
  final ValueNotifier<double?> areaNotifier = ValueNotifier<double?>(null);
  final ValueNotifier<String?> imagePathNotifier = ValueNotifier<String?>(null);
  Map<String, dynamic> objectTypeData = {};

  @override
  initState() {
    super.initState();
    initialize();
  }

  initialize() {
    objectNameController.text = widget.objectData?["objectName"] ?? "";
    heightController.text = widget.objectData?["height"].toString() ?? "";
    widthController.text = widget.objectData?["Width"].toString() ?? "";
    topController.text = widget.objectData?["top"].toString() ?? "";
    bottomController.text = widget.objectData?["bottom"].toString() ?? "";
    leftController.text = widget.objectData?["left"].toString() ?? "";
    rightController.text = widget.objectData?["right"].toString() ?? "";
    objectTypeData = Map<String, dynamic>.from(
      widget.objectData?["objectType"] ?? {},
    );
    objectTypeNotifier.value = objectTypeData["name"];
    areaNotifier.value = widget.objectData?["areaSqft"];
    imagePathNotifier.value = widget.objectData?["obstacleimage"]["imagePath"];
  }

  void calculateArea({String? height, String? width}) {
    if (height == null || width == null || height.isEmpty || width.isEmpty) {
      areaNotifier.value = null;
      return;
    }
    final double dHeight = double.parse(height);
    final double dWidth = double.parse(width);
    final double area = (dHeight * dWidth) / 144;
    areaNotifier.value = area;
  }

  String getHorizontalDifference(String value) {
    String difference = "";
    if (value.isNotEmpty &&
        value.isValidNumber &&
        double.parse(value) < widget.wallWidth) {
      final double position = double.parse(value);
      final double objectWidth = double.parse(widthController.text);
      difference = (widget.wallWidth - (position + objectWidth)).toString();
    }
    return difference;
  }

  String getVerticalDifference(String value) {
    String difference = "";
    if (value.isNotEmpty &&
        value.isValidNumber &&
        double.parse(value) < widget.wallHeight) {
      final double position = double.parse(value);
      final double objectHeight = double.parse(heightController.text);
      difference = (widget.wallHeight - (position + objectHeight)).toString();
    }
    return difference;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final notifier = ref.read(wallProvider.notifier);
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: ColorsConst.primary,
                    ),
                    onPressed: () async {
                      if (_formKey.currentState?.validate() ?? false) {
                        if (imagePathNotifier.value == null) {
                          showCustomSnackBar(
                            message:
                                'Please add image of the object to proceed.',
                          );
                          return;
                        }
                        final String objectID =
                            widget.objectData?["mobileobstaclecode"] ??
                            "OB_${DateTime.now().toUniqueID()}";
                        final Map<String, dynamic> object = {
                          "wallID": widget.wallData["mobilewallcode"],
                          "objectType": objectTypeData,
                          "objectName": objectNameController.text,
                          "height": double.parse(heightController.text),
                          "Width": double.parse(widthController.text),
                          "areaSqft": areaNotifier.value,
                          "obstacleimage": {
                            "imagePath": imagePathNotifier.value,
                            "uploadedAt": "",
                            "serverUrl": "",
                          },
                          "top": double.parse(topController.text),
                          "bottom": double.parse(bottomController.text),
                          "left": double.parse(leftController.text),
                          "right": double.parse(rightController.text),
                          "mobileobstaclecode": objectID,
                          "isCompleted": true,
                        };
                        await notifier.addObject(id: objectID, object: object);
                        if (widget.objectData == null) {
                          List<String> objectIds = List<String>.from(
                            widget.wallData["objectIDs"],
                          );
                          objectIds.add(objectID);
                          Map<String, dynamic> updatedWall = widget.wallData;
                          updatedWall["objectIDs"] = objectIds;
                          notifier.updateWallData(
                            id: widget.wallData["mobilewallcode"],
                            wall: updatedWall,
                          );
                        } else {
                          await notifier.getWallData(
                            wallID: widget.wallData["mobilewallcode"],
                          );
                        }
                        Head.back();
                        CustomLogger.pP(object);
                      }
                    },
                    child: const Text(
                      "Save",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Head.back(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: ColorsConst.iconGrey,
                      size: 22.0,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    ValueListenableBuilder(
                      valueListenable: objectTypeNotifier,
                      builder: (context, val, _) {
                        return Column(
                          children: [
                            CustomDropDownFormField(
                              value: val,
                              label: "Object Type",
                              validator: (val) {
                                if (val == null || val.isEmpty) {
                                  return "Required";
                                }
                                return null;
                              },
                              items: objects
                                  .map<DropdownMenuItem<String>>(
                                    (Map<String, dynamic> o) =>
                                        DropdownMenuItem(
                                          value: o["name"],
                                          child: Text(o["name"]),
                                        ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                objectTypeNotifier.value = v;
                                objectTypeData = objects.firstWhere(
                                  (o) => o["name"] == v,
                                  orElse: () => {},
                                );
                              },
                            ),
                            if (val == "Other") ...[
                              const SizedBox(height: 16.0),
                              CustomTextField(
                                controller: objectNameController,
                                keyboardType: TextInputType.number,
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return "Required";
                                  }
                                  return null;
                                },
                                label: "Object name",
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16.0),
                    Row(
                      spacing: 16.0,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: heightController,
                            onChanged: (height) => calculateArea(
                              height: height,
                              width: widthController.text,
                            ),
                            keyboardType: TextInputType.number,
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return "Required";
                              } else if (double.parse(val) < 1.0) {
                                return "Invalid height";
                              }
                              return null;
                            },
                            label: "Height",
                            hint: "in",
                          ),
                        ),
                        Expanded(
                          child: CustomTextField(
                            controller: widthController,
                            onChanged: (width) => calculateArea(
                              width: width,
                              height: heightController.text,
                            ),
                            keyboardType: TextInputType.number,
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return "Required";
                              } else if (double.parse(val) < 1.0) {
                                return "Invalid width";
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
                    ValueListenableBuilder(
                      valueListenable: areaNotifier,
                      builder: (context, area, _) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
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
                                  if (area != null && area > 0.0) ...[
                                    TextSpan(
                                      text: "$area sqft",
                                      // text: "${state.area} sqft",
                                      style: const TextStyle(
                                        color: ColorsConst.textGrey2,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 16.0),
                            // CustomDropDownFormField(
                            //   label: "From Object",
                            //   items: objects
                            //       .map<DropdownMenuItem<String>>(
                            //         (String o) =>
                            //             DropdownMenuItem(value: o, child: Text(o)),
                            //       )
                            //       .toList(),
                            //   onChanged: (v) {},
                            // ),
                            // const SizedBox(height: 16.0),
                            const QuestionText(text: "Position"),
                            const SizedBox(height: 7.0),
                            Row(
                              spacing: 12.0,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                PositionTextField(
                                  canEdit: area != null && area > 0.0,
                                  icon: Icons.east_rounded,
                                  controller: leftController,
                                  onChanged: (val) {
                                    rightController.text =
                                        getHorizontalDifference(val);
                                  },
                                  validator: (val) {
                                    if (val == null || val.isEmpty) {
                                      return "Required";
                                    }
                                    return null;
                                  },
                                ),
                                Column(
                                  spacing: 12.0,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    PositionTextField(
                                      canEdit: area != null && area > 0.0,
                                      validator: (val) {
                                        if (val == null || val.isEmpty) {
                                          return "Required";
                                        }
                                        return null;
                                      },
                                      icon: Icons.south_rounded,
                                      onChanged: (val) {
                                        bottomController.text =
                                            getVerticalDifference(val);
                                      },
                                      controller: topController,
                                    ),
                                    ValueListenableBuilder(
                                      valueListenable: imagePathNotifier,
                                      builder: (context, path, _) {
                                        return GestureDetector(
                                          onTap: path != null
                                              ? null
                                              : () async {
                                                  final String? imagePath =
                                                      await notifier
                                                          .pickObjectImage();
                                                  if (imagePath != null) {
                                                    imagePathNotifier.value =
                                                        imagePath;
                                                  }
                                                },
                                          child: Container(
                                            height: screenWidth! * 0.3,
                                            width: screenWidth! * 0.3,
                                            decoration: BoxDecoration(
                                              image: path == null
                                                  ? null
                                                  : DecorationImage(
                                                      image: FileImage(
                                                        File(path),
                                                      ),
                                                      fit: BoxFit.cover,
                                                    ),
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                              border: Border.all(
                                                color: ColorsConst.primary
                                                    .withValues(alpha: 0.15),
                                              ),
                                              color: path == null
                                                  ? ColorsConst.primary
                                                        .withValues(
                                                          alpha: 0.125,
                                                        )
                                                  : null,
                                            ),
                                            child: path == null
                                                ? const Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      Icon(
                                                        Icons.image,
                                                        color:
                                                            ColorsConst.primary,
                                                      ),
                                                      SizedBox(height: 8.0),
                                                      Text(
                                                        "Add Image",
                                                        style: TextStyle(
                                                          color: ColorsConst
                                                              .textGrey2,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                : Stack(
                                                    children: [
                                                      Positioned(
                                                        right: 0.0,
                                                        child: IconButton(
                                                          style: IconButton.styleFrom(
                                                            backgroundColor:
                                                                ColorsConst
                                                                    .black
                                                                    .withValues(
                                                                      alpha:
                                                                          0.4,
                                                                    ),
                                                          ),
                                                          onPressed: () async {
                                                            final String?
                                                            imagePath =
                                                                await notifier
                                                                    .pickObjectImage();
                                                            if (imagePath !=
                                                                null) {
                                                              notifier
                                                                  .deleteObjectImage(
                                                                    path,
                                                                  );
                                                              imagePathNotifier
                                                                      .value =
                                                                  imagePath;
                                                            }
                                                          },
                                                          icon: const Icon(
                                                            Icons
                                                                .cached_rounded,
                                                            color: ColorsConst
                                                                .white,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                          ),
                                        );
                                      },
                                    ),
                                    PositionTextField(
                                      canEdit: area != null && area > 0.0,
                                      validator: (val) {
                                        if (val == null || val.isEmpty) {
                                          return "Required";
                                        }
                                        return null;
                                      },
                                      icon: Icons.north_rounded,
                                      onChanged: (val) {
                                        topController.text =
                                            getVerticalDifference(val);
                                      },
                                      controller: bottomController,
                                    ),
                                  ],
                                ),
                                PositionTextField(
                                  canEdit: area != null && area > 0.0,
                                  onChanged: (val) {
                                    leftController.text =
                                        getHorizontalDifference(val);
                                  },
                                  validator: (val) {
                                    if (val == null || val.isEmpty) {
                                      return "Required";
                                    }
                                    return null;
                                  },
                                  icon: Icons.west_rounded,
                                  controller: rightController,
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: MediaQuery.of(context).viewPadding.bottom),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
