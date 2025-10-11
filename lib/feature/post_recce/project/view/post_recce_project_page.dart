import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/post_recce_project_riverpod.dart';
import 'widgets/widgets.dart';

class PostRecceProjectPage extends ConsumerStatefulWidget {
  const PostRecceProjectPage({super.key});

  @override
  ConsumerState<PostRecceProjectPage> createState() =>
      _PostRecceProjectPageState();
}

class _PostRecceProjectPageState extends ConsumerState<PostRecceProjectPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) async => await ref
          .read(postRecceProjectProvider.notifier)
          .loadProjectsandPlans(),
    );
  }

  @override
  void deactivate() {
    super.deactivate();
    ref.invalidate(postRecceProjectProvider);
  }

  @override
  void dispose() {
    super.dispose();
    _searchController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(postRecceProjectProvider);
    final notifier = ref.read(postRecceProjectProvider.notifier);
    return Scaffold(
      floatingActionButton: state.status == ApiStatus.loading
          ? null
          : FloatingActionButton(
              onPressed: () =>
                  notifier.loadProjectsandPlans(isRefreshing: true),
              backgroundColor: ColorsConst.violet,
              child: const Icon(
                Icons.refresh_rounded,
                color: ColorsConst.white,
              ),
            ),
      appBar: const CustomAppBar(showBackButton: true, title: "Post Recce"),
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
                                onTileTap: () => notifier.goToRoomPage(
                                  school: state.searchedPlans[index],
                                ),
                                onImagePick: () => notifier.pickImage(
                                  state.searchedPlans[index],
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
