import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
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

  void goToConsentFormPage(Map<String, dynamic> schoolData) {
    Head.to(AppPages.consentForm, arguments: schoolData);
  }

  void goToRoomPage({required Map<String, dynamic> school}) {
    Head.to(
      AppPages.preRecceRoom,
      arguments: PreRecceRoomPageData(school: school),
    );
  }

  Timer? _debounce;

  void searchSchoolByName(String? val) {
    state = state.copywith(isSearchingPlans: true);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (val == null || val.isEmpty) {
        state = state.copywith(
          searchedPlans: state.plans,
          isSearchingPlans: false,
        );
        return;
      }
      final List<Map<String, dynamic>> searchedOutput = state.plans
          .where(
            (p) => p["schoolName"].toString().toLowerCase().contains(
              val.toLowerCase(),
            ),
          )
          .toList();
      state = state.copywith(
        searchedPlans: searchedOutput,
        isSearchingPlans: false,
      );
    });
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
        state = state.copywith(
          status: ApiStatus.success,
          plans: plansByID,
          searchedPlans: plansByID,
        );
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

  Future<void> uploadConsent({
    required String signaturePath,
    required Map<String, dynamic> formData,
    required Map<String, dynamic> schoolData,
  }) async {
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      state = state.copywith(status: ApiStatus.loading);
      final result = await repository.uploadConsentForm(
        formData: formData,
        signaturePath: signaturePath,
      );
      await result.fold(
        (failure) {
          state = state.copywith(status: ApiStatus.error);
          showCustomSnackBar(message: failure.message ?? 'An error occurred');
        },
        (apiData) async {
          schoolData["consentFormSubmited"] = true;
          final storeResult = await repository.storeProjectLocally(
            id: schoolData["projectId"].toString(),
            project: schoolData,
          );
          storeResult.fold((failure) {
            showCustomSnackBar(
              message:
                  failure.message ??
                  'Failed to store project with ID : ${schoolData["projectId"]}',
            );
          }, (_) {});
          state = state.copywith(status: ApiStatus.initial);
          showCustomSnackBar(
            message: apiData["message"] ?? 'Form submitted successfully!',
          );
        },
      );
    } else {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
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

final projectProvider =
    StateNotifierProvider<ProjectStateNotifier, ProjectState>(
      (ref) => sl<ProjectStateNotifier>(),
    );
