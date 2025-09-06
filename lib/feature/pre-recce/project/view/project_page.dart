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
  Widget build(BuildContext context) {
    final state = ref.watch(projectProvider);
    final notifier = ref.read(projectProvider.notifier);
    return Scaffold(
      floatingActionButton: state.status == ApiStatus.loading
          ? null
          : FloatingActionButton(
              onPressed: () =>
                  notifier.loadProjectsandPlans(isRefreshing: true),
              backgroundColor: ColorsConst.primary,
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
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [ColorsConst.white, ColorsConst.lightIndigo],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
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
                    Expanded(
                      child: state.plans.isEmpty
                          ? const CustomNoDataWidget(heading: "No plans found")
                          : ListView.separated(
                              padding: const EdgeInsets.only(
                                top: 20.0,
                                bottom: 80.0,
                              ),
                              itemCount: state.plans.length,
                              itemBuilder: (context, index) => PlanTile(
                                plan: state.plans[index],
                                onButtonTap: () {},
                                onTileTap: () => notifier.goToRoomPage(
                                  school: state.plans[index],
                                ),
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
