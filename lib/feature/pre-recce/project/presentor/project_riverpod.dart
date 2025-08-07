import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/networkChecker/network_checker.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'project_repository.dart';
import 'project_state.dart';

class ProjectStateNotifier extends StateNotifier<ProjectState> {
  final ProjectRepository repository;
  ProjectStateNotifier({required this.repository})
    : super(const ProjectState());

  Future<void> loadProjectsandPlans({bool isRefreshing = false}) async {
    state = state.copywith(status: ApiStatus.loading);
    final stopwatch = Stopwatch()..start();
    final isConnected = await NetworkChecker.hasInternetConnection();
    stopwatch.stop();
    print('Execution time: ${stopwatch.elapsed.inSeconds} sec');
    if (isConnected) {
      final result = await repository.getProjects(tempUserID);
      await result.fold(
        (failure) {
          state = state.copywith(status: ApiStatus.error);
          showCustomSnackBar(message: failure.message ?? 'An error occurred');
        },
        (apiData) async {
          final List<Map<String, dynamic>> allProjects =
              List<Map<String, dynamic>>.from(apiData["data"]);
          for (Map<String, dynamic> project in allProjects) {
            final storeResult = await repository.storeProjectLocally(
              id: project["projectId"].toString(),
              project: project,
            );
            storeResult.fold((failure) {
              showCustomSnackBar(
                message:
                    failure.message ??
                    'Failed to store project with ID : ${project["projectId"]}',
              );
            }, (_) {});
          }
          state = state.copywith(status: ApiStatus.success);
        },
      );
    }
    if (isRefreshing && !isConnected) {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
    final localResult = repository.getLocalProjects();
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        state = state.copywith(status: ApiStatus.success, projects: apiData);
      },
    );
  }
}

final projectProvider =
    StateNotifierProvider<ProjectStateNotifier, ProjectState>(
      (ref) => sl<ProjectStateNotifier>(),
    );
