import 'package:can_image/core/extensions/custom_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/raise_issue_riverpod.dart';
import 'widgets/widgets.dart';

class RaiseIssueFormPage extends ConsumerStatefulWidget {
  const RaiseIssueFormPage({super.key});

  @override
  ConsumerState<RaiseIssueFormPage> createState() => RaiseIssueFormPageState();
}

class RaiseIssueFormPageState extends ConsumerState<RaiseIssueFormPage> {
  final TextEditingController _descriptionController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final List<String> departments = [
    "Execution - App",
    "Execution - DAT",
    "Execution - PC",
    "Execution - VRO",
  ];
  final List<String> features = [
    "Pre Recce",
    "Execution",
    "Post Recce",
    "Other",
  ];

  @override
  void deactivate() {
    super.deactivate();
    ref.invalidate(raiseIssueProvider);
  }

  @override
  void dispose() {
    super.dispose();
    _descriptionController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(raiseIssueProvider);
    final notifier = ref.read(raiseIssueProvider.notifier);
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true, title: "Raise Issue"),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: formKey,
              child: Column(
                spacing: 16.0,
                children: [
                  CustomDropDownFormField(
                    label: "Assign Departement *",
                    hint: "Select assign departement",
                    value: state.department,
                    items: departments
                        .map(
                          (d) => DropdownMenuItem<String>(
                            value: d,
                            child: Text(d),
                          ),
                        )
                        .toList(),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please select department";
                      }
                      return null;
                    },
                    onChanged: notifier.updateDepartment,
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Date : ${DateTime.now().toDateText}",
                      style: const TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w600,
                        color: ColorsConst.textBlack,
                      ),
                    ),
                  ),
                  CustomDropDownFormField(
                    label: "Feature *",
                    hint: "Select feature",
                    value: state.feature,
                    items: features
                        .map(
                          (d) => DropdownMenuItem<String>(
                            value: d,
                            child: Text(d),
                          ),
                        )
                        .toList(),
                    onChanged: notifier.updateFeature,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please select a feature";
                      }
                      return null;
                    },
                  ),
                  if (state.loadingData) ...[
                    const CustomLoader(),
                  ] else ...[
                    if (state.feature != null) ...[
                      state.allProjects.isEmpty
                          ? NoDataText("No projects found for ${state.feature}")
                          : CustomDropDownFormField(
                              label: "Project *",
                              hint: "Select project",
                              items: [],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Please select a project";
                                }
                                return null;
                              },
                            ),
                    ],
                    if (state.project != null) ...[
                      state.allPlans.isEmpty
                          ? NoDataText("No school found for ${state.feature}")
                          : CustomDropDownFormField(
                              label: "School *",
                              hint: "Select school",
                              items: [],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Please select a school";
                                }
                                return null;
                              },
                            ),
                    ],
                    if (state.plan != null) ...[
                      state.allRooms.isEmpty
                          ? NoDataText("No rooms found for ${state.feature}")
                          : CustomDropDownFormField(
                              label: "Room",
                              hint: "Select room",
                              items: [],
                            ),
                    ],
                    if (state.room != null) ...[
                      state.allWalls.isEmpty
                          ? NoDataText("No walls found for ${state.feature}")
                          : CustomDropDownFormField(
                              label: "Wall",
                              hint: "Select wall",
                              items: [],
                            ),
                    ],
                    if (state.wall != null) ...[
                      state.allPanels.isEmpty
                          ? NoDataText("No panels found for ${state.feature}")
                          : CustomDropDownFormField(
                              label: "Panel",
                              hint: "Select panel",
                              items: [],
                            ),
                    ],
                  ],
                  CustomTextField(
                    controller: _descriptionController,
                    label: "Description",
                    hint: "Describe the issue in detail",
                    minLines: 3,
                    maxLines: 5,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter issue description";
                      }
                      return null;
                    },
                  ),
                  CustomButton(
                    name: "Submit Ticket",
                    onTap: () {
                      if (formKey.currentState?.validate() ?? false) {}
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
