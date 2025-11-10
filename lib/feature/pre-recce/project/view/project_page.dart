import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/project_riverpod.dart';
import 'widgets/widgets.dart';

class ProjectPage extends ConsumerStatefulWidget {
  const ProjectPage({super.key});

  @override
  ConsumerState<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends ConsumerState<ProjectPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) async =>
          await ref.read(projectProvider.notifier).loadProjectsandPlans(),
    );
  }

  @override
  void deactivate() {
    super.deactivate();
    ref.invalidate(projectProvider);
  }

  @override
  void dispose() {
    super.dispose();
    _searchController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(projectProvider);
    final notifier = ref.read(projectProvider.notifier);
    return Scaffold(
      floatingActionButton: state.status == ApiStatus.loading
          ? null
          : FloatingActionButton(
              heroTag: null,
              onPressed: () =>
                  notifier.loadProjectsandPlans(isRefreshing: true),
              backgroundColor: ColorsConst.violet,
              child: const Icon(
                Icons.refresh_rounded,
                color: ColorsConst.white,
              ),
            ),
      appBar: const CustomAppBar(showBackButton: true, title: "Pre-Recce"),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          child: state.status == ApiStatus.loading
              ? const CustomLoader()
              : state.projects.isEmpty
              ? const CustomNoDataWidget(heading: "No projects found")
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        "Project",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: ColorsConst.textBlack,
                        ),
                      ),
                    ),
                    const SizedBox(height: 7.0),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0),
                      padding: const EdgeInsets.symmetric(horizontal: 15.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.0),
                        border: Border.all(
                          color: ColorsConst.borderGrey,
                          width: 1.0,
                        ),
                      ),
                      child: DropdownButton<String>(
                        value: state.selectedProjectName,
                        isExpanded: true,
                        underline: const SizedBox(),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: ColorsConst.iconGrey,
                        ),
                        hint: const Text(
                          "Select Project",
                          style: TextStyle(color: ColorsConst.textGrey),
                        ),
                        items: state.projects
                            .map<DropdownMenuItem<String>>(
                              (p) => DropdownMenuItem<String>(
                                value: p["projectName"],
                                onTap: () => notifier.loadPlansByProjectID(
                                  projectID: p["projectId"],
                                ),
                                child: Text("${p["projectName"]}"),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            notifier.updateSelectedProjectName(value!),
                      ),
                    ),
                    if (state.plans.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(
                          top: 16.0,
                          left: 15.0,
                          right: 16.0,
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: notifier.searchSchoolByName,
                          style: const TextStyle(color: ColorsConst.textBlack),
                          decoration: InputDecoration(
                            isCollapsed: true,
                            suffixIcon: const Icon(
                              Icons.search,
                              color: ColorsConst.violet,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 11.0,
                              horizontal: 15.0,
                            ),
                            hintText: "Search by school name",
                            hintStyle: const TextStyle(
                              color: ColorsConst.textGrey,
                            ),
                            border: borderDeco,
                            enabledBorder: borderDeco,
                            disabledBorder: borderDeco,
                            focusedBorder: borderDeco,
                          ),
                        ),
                      ),
                    ],
                    Expanded(
                      child: state.searchedPlans.isEmpty
                          ? const CustomNoDataWidget(heading: "No plans found")
                          : state.isSearchingPlans
                          ? const CustomLoader()
                          : ListView.separated(
                              padding: const EdgeInsets.only(
                                top: 20.0,
                                bottom: 80.0,
                              ),
                              itemCount: state.searchedPlans.length,
                              itemBuilder: (context, index) => PlanTile(
                                plan: state.searchedPlans[index],
                                onButtonTap: () => notifier.goToConsentFormPage(
                                  state.searchedPlans[index],
                                ),
                                onTileTap: () => notifier.goToRoomPage(
                                  school: state.searchedPlans[index],
                                ),
                                onVRIUpload: () => notifier.gotoVriPage(
                                  plan: state.searchedPlans[index],
                                ),
                                // onVRIUpload: () => notifier.uploadVRIData(
                                //   schoolData: state.searchedPlans[index],
                                // ),
                              ),
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 28.0),
                            ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
