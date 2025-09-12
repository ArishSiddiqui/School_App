import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../../../config/navigation/navigator.dart';
import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/networkChecker/network_checker.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'execution_project_repository.dart';
import 'execution_project_state.dart';

class ExecutionProjectStateNotifier
    extends StateNotifier<ExecutionProjectState> {
  final ExecutionProjectRepository repository;
  ExecutionProjectStateNotifier({required this.repository})
    : super(const ExecutionProjectState());

  void goToConsentFormPage() {
    // Head.to(
    //   AppPages.preReccePlan,
    // );
  }

  void goToRoomPage({required Map<String, dynamic> school}) {
    Head.to(
      AppPages.preRecceRoom,
      arguments: PreRecceRoomPageData(school: school),
    );
  }

  void updateSelectedProjectName(String name) {
    state = state.copywith(selectedProjectName: name);
  }

  void loadPlansByProjectID({required int projectID}) {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = repository.getLocalPlans();
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        final List<Map<String, dynamic>> plansByID = apiData
            .where((p) => p["projectId"] == projectID)
            .toList();
        state = state.copywith(status: ApiStatus.success, plans: plansByID);
      },
    );
  }

  Future<void> loadProjectsandPlans({bool isRefreshing = false}) async {
    state = state.copywith(status: ApiStatus.loading);
    await _loadProjects(isRefreshing: isRefreshing);
    await _loadPlans(isRefreshing: isRefreshing);
    state = state.copywith(status: ApiStatus.initial);
  }

  Future<void> _loadProjects({bool isRefreshing = false}) async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final result = await repository.getProjects(userID);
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
        state = state.copywith(projects: apiData);
      },
    );
  }

  Future<void> _loadPlans({bool isRefreshing = false}) async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final result = await repository.getPlans(userID);
      await result.fold(
        (failure) {
          state = state.copywith(status: ApiStatus.error);
          showCustomSnackBar(message: failure.message ?? 'An error occurred');
        },
        (apiData) async {
          final List<Map<String, dynamic>> allPlans =
              List<Map<String, dynamic>>.from(apiData["data"]);
          for (Map<String, dynamic> plan in allPlans) {
            final storeResult = await repository.storePlanLocally(
              id: plan["planId"].toString(),
              plan: plan,
            );
            storeResult.fold((failure) {
              showCustomSnackBar(
                message:
                    failure.message ??
                    'Failed to store project with ID : ${plan["planId"]}',
              );
            }, (_) {});
          }
        },
      );
    }
    if (isRefreshing && !isConnected) {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
  }
}

final executionProjectProvider =
    StateNotifierProvider<ExecutionProjectStateNotifier, ExecutionProjectState>(
      (ref) => sl<ExecutionProjectStateNotifier>(),
    );
