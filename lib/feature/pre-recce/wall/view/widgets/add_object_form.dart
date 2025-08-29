import 'package:flutter/material.dart';

import '../../../../../config/navigation/navigator.dart';
import '../../../../../core/const/app_const.dart';
import '../../../../../core/const/color_const.dart';
import '../../../../../core/custom/custom.dart';
import 'widgets.dart';

class AddObjectForm extends StatefulWidget {
  final double wallHeight;
  final double wallWidth;
  const AddObjectForm({
    required this.wallHeight,
    required this.wallWidth,
    super.key,
  });

  @override
  State<AddObjectForm> createState() => _AddObjectFormState();
}

class _AddObjectFormState extends State<AddObjectForm> {
  final List<String> objects = ["Door", "Window", "Beam", "Other"];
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

  @override
  Widget build(BuildContext context) {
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
                onPressed: () {
                  if (_formKey.currentState?.validate() ?? false) {}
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
                                (String o) =>
                                    DropdownMenuItem(value: o, child: Text(o)),
                              )
                              .toList(),
                          onChanged: (v) {
                            objectTypeNotifier.value = v;
                          },
                        ),
                        if (val == "Other") ...[
                          const SizedBox(height: 16.0),
                          CustomTextField(
                            controller: objectNameController,
                            // onChanged: (width) => notifier.calculateArea(
                            //   width: width,
                            //   height: heightController.text,
                            // ),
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
                                final double position = double.parse(val);
                                final difference = widget.wallWidth - position;
                                rightController.text = difference.toString();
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
                                  controller: topController,
                                ),
                                Container(
                                  height: screenWidth! * 0.25,
                                  width: screenWidth! * 0.25,
                                  color: ColorsConst.bgGrey,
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
                                  controller: bottomController,
                                ),
                              ],
                            ),
                            PositionTextField(
                              canEdit: area != null && area > 0.0,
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
  }
}
