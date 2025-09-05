import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/project_riverpod.dart';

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
      appBar: const CustomAppBar(showBackButton: true),
      body: SafeArea(
        child: state.status == ApiStatus.loading
            ? const CustomLoader()
            : state.projects.isEmpty
            ? const CustomNoDataWidget(heading: "No projects found")
            : ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                itemCount: state.projects.length,
                itemBuilder: (context, index) => ListTile(
                  onTap: () => notifier.goToPlanPage(
                    projectID: state.projects[index]["projectId"],
                    projectName: state.projects[index]["projectName"],
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
                  title: Text(state.projects[index]["projectName"]),
                ),
                separatorBuilder: (_, __) =>
                    const Divider(height: 0.0, color: ColorsConst.borderGrey),
              ),
      ),
    );
  }
}
