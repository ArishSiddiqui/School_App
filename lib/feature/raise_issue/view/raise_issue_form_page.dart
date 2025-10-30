import 'package:can_image/core/extensions/custom_extensions.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../../../config/navigation/navigator.dart';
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
  final String todayDate = DateTime.now().toDateText;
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
    ref.invalidate(getRaisedIssueProvider);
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
      appBar: CustomAppBar(
        showBackButton: true,
        title: "Raise Issue",
        actions: [
          IconButton(
            onPressed: () => Head.to(AppPages.raiseTicketHistory),
            icon: const Icon(
              Icons.history_rounded,
              color: ColorsConst.iconBlack,
            ),
            tooltip: "History",
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          child: state.status == ApiStatus.loading
              ? const UploadingWidget()
              : SingleChildScrollView(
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
                            "Date : $todayDate",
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
                                ? NoDataText(
                                    "No projects found for ${state.feature}",
                                  )
                                : CustomDropDownFormField(
                                    label: "Project *",
                                    hint: "Select project",
                                    value: state.project?["projectName"],
                                    items: state.allProjects
                                        .map(
                                          (d) => DropdownMenuItem<String>(
                                            value: d["projectName"],
                                            child: Text(d["projectName"] ?? ""),
                                            onTap: () =>
                                                notifier.updateProject(d),
                                          ),
                                        )
                                        .toList(),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return "Please select a project";
                                      }
                                      return null;
                                    },
                                    onChanged: (_) {},
                                  ),
                          ],
                          if (state.project != null) ...[
                            state.allPlans.isEmpty ||
                                    state.filteredPlans.isEmpty
                                ? NoDataText(
                                    "No school found for ${state.feature}",
                                  )
                                : CustomDropDownFormField(
                                    label: "School *",
                                    hint: "Select school",
                                    value: state.plan?["schoolName"],
                                    items: state.filteredPlans
                                        .map(
                                          (d) => DropdownMenuItem<String>(
                                            value: d["schoolName"],
                                            child: Text(d["schoolName"] ?? ""),
                                            onTap: () => notifier.updatePlan(d),
                                          ),
                                        )
                                        .toList(),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return "Please select a school";
                                      }
                                      return null;
                                    },
                                    onChanged: (_) {},
                                  ),
                          ],
                          if (state.plan != null) ...[
                            state.allRooms.isEmpty ||
                                    state.filteredRooms.isEmpty
                                ? NoDataText(
                                    "No rooms found for ${state.feature}",
                                  )
                                : CustomDropDownFormField(
                                    label: "Room",
                                    hint: "Select room",
                                    value:
                                        state.room?[state.feature == "Pre Recce"
                                            ? "roomname"
                                            : "roomName"],
                                    items: state.filteredRooms
                                        .map(
                                          (d) => DropdownMenuItem<String>(
                                            value:
                                                d[state.feature == "Pre Recce"
                                                    ? "roomname"
                                                    : "roomName"],
                                            child: Text(
                                              d[state.feature == "Pre Recce"
                                                      ? "roomname"
                                                      : "roomName"] ??
                                                  "",
                                            ),
                                            onTap: () => notifier.updateRoom(d),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (_) {},
                                  ),
                          ],
                          if (state.room != null) ...[
                            state.allWalls.isEmpty ||
                                    state.filteredWalls.isEmpty
                                ? NoDataText(
                                    "No walls found for ${state.feature}",
                                  )
                                : CustomDropDownFormField(
                                    label: "Wall",
                                    hint: "Select wall",
                                    value:
                                        state.wall?[state.feature == "Pre Recce"
                                            ? "wallDirection"
                                            : state.feature == "Other"
                                            ? "wallName"
                                            : "direction"],
                                    items: state.filteredWalls
                                        .map(
                                          (d) => DropdownMenuItem<String>(
                                            value:
                                                d[state.feature == "Pre Recce"
                                                    ? "wallDirection"
                                                    : state.feature == "Other"
                                                    ? "wallName"
                                                    : "direction"],
                                            child: Text(
                                              d[state.feature == "Pre Recce"
                                                      ? "wallDirection"
                                                      : state.feature == "Other"
                                                      ? "wallName"
                                                      : "direction"] ??
                                                  "",
                                            ),
                                            onTap: () => notifier.updateWall(d),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (_) {},
                                  ),
                          ],
                          if (state.wall != null) ...[
                            state.allPanels.isEmpty ||
                                    state.filteredPanels.isEmpty
                                ? NoDataText(
                                    "No panels found for ${state.feature}",
                                  )
                                : CustomDropDownFormField(
                                    label: "Panel",
                                    hint: "Select panel",
                                    value: state.panel?["panelName"],
                                    items: state.filteredPanels
                                        .map(
                                          (d) => DropdownMenuItem<String>(
                                            value: d["panelName"],
                                            child: Text(
                                              d["panelName"] ?? "",
                                              // maxLines: 1,
                                              // overflow: TextOverflow.ellipsis,
                                            ),
                                            onTap: () =>
                                                notifier.updatePanel(d),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (_) {},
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
                        DottedBorder(
                          radius: const Radius.circular(10.0),
                          borderType: BorderType.RRect,
                          strokeWidth: 0.5,
                          color: ColorsConst.purple,
                          dashPattern: const [8, 2],
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12.0),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            child: state.pickingFile
                                ? const CustomLoader()
                                : InkWell(
                                    onTap:
                                        state.filePath != null &&
                                            (state.filePath?.isNotEmpty ??
                                                false)
                                        ? notifier.goToFileViewerPage
                                        : () => showModalBottomSheet(
                                            backgroundColor: ColorsConst.white,
                                            isDismissible: false,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(24.0),
                                            ),
                                            context: context,
                                            builder: (context) {
                                              final List<Map<String, dynamic>>
                                              mediaOptions = [
                                                {
                                                  "name": "camera_image",
                                                  "label":
                                                      "Pick image from camera",
                                                  "icon": Icons
                                                      .photo_camera_rounded,
                                                },
                                                {
                                                  "name": "gallery_image",
                                                  "label":
                                                      "Pick image from gallery",
                                                  "icon": Icons
                                                      .photo_library_rounded,
                                                },
                                                {
                                                  "name": "camera_video",
                                                  "label":
                                                      "Pick video from camera",
                                                  "icon":
                                                      Icons.videocam_rounded,
                                                },
                                                {
                                                  "name": "gallery_video",
                                                  "label":
                                                      "Pick video from gallery",
                                                  "icon": Icons
                                                      .video_library_rounded,
                                                },
                                              ];
                                              return SafeArea(
                                                child: Container(
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          24.0,
                                                        ),
                                                    gradient:
                                                        lightYellowGradient,
                                                  ),
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          top: 20.0,
                                                        ),
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: mediaOptions
                                                          .map<Widget>(
                                                            (o) => ListTile(
                                                              leading: Icon(
                                                                o["icon"],
                                                                color:
                                                                    ColorsConst
                                                                        .purple,
                                                              ),
                                                              title: Text(
                                                                o["label"],
                                                              ),
                                                              onTap: () => notifier
                                                                  .pickFile(
                                                                    name:
                                                                        o["name"],
                                                                  ),
                                                            ),
                                                          )
                                                          .toList(),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                    child: Row(
                                      spacing: 12.0,
                                      children: [
                                        const Icon(
                                          Icons.attachment_rounded,
                                          color: ColorsConst.purple,
                                        ),
                                        Expanded(
                                          child: Text(
                                            state.filePath != null &&
                                                    (state
                                                            .filePath
                                                            ?.isNotEmpty ??
                                                        false)
                                                ? state.filePath
                                                          ?.split("/")
                                                          .last ??
                                                      ""
                                                : "Add Attachment",
                                          ),
                                        ),
                                        if (state.filePath != null &&
                                            (state.filePath?.isNotEmpty ??
                                                false)) ...[
                                          InkWell(
                                            onTap: notifier.clearFile,
                                            child: const Icon(
                                              Icons.clear_rounded,
                                              color: ColorsConst.warningRed,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                          ),
                        ),
                        CustomButton(
                          name: "Submit Ticket",
                          onTap: () {
                            if (formKey.currentState?.validate() ?? false) {
                              notifier.uploadIssue(
                                date: todayDate,
                                description: _descriptionController.text,
                              );
                            }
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
