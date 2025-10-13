import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_compress/video_compress.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/networkChecker/network_checker.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import '../../../core/custom/custom.dart';
import 'raise_issue_repository.dart';
import 'raise_issue_state.dart';

class RaiseIssueStateNotifier extends StateNotifier<RaiseIssueState> {
  final RaiseIssueRepository repository;
  final ImageVideoPicker picker;
  RaiseIssueStateNotifier({required this.repository, required this.picker})
    : super(const RaiseIssueState());

  void updateDepartment(String? department) {
    state = state.copyWith(department: department);
  }

  void updateFeature(String? feature) {
    state = state.copyWith(feature: feature, loadingData: true);
    if (feature == "Pre Recce") {
      _getAllPreRecceData();
    } else if (feature == "Execution") {
      _getAllExecutionData();
    } else if (feature == "Post Recce") {
      _getAllPostRecceData();
    } else if (feature == "Other") {}
    state = state.copyWith(loadingData: false);
  }

  _getAllPreRecceData() {
    final localResult1 = repository.getAllLocalPreRecceProjects();
    localResult1.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Pre-Recce project data.',
        );
      },
      (apiData) {
        state = state.copyWith(allProjects: apiData, status: ApiStatus.success);
      },
    );

    final localResult2 = repository.getAllLocalPreReccePlans();
    localResult2.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Pre-Recce plan data.',
        );
      },
      (apiData) {
        state = state.copyWith(allPlans: apiData, status: ApiStatus.success);
      },
    );

    final localResult3 = repository.getAllLocalPreRecceRooms();
    localResult3.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Pre-Recce room data.',
        );
      },
      (apiData) {
        state = state.copyWith(allRooms: apiData, status: ApiStatus.success);
      },
    );

    final localResult4 = repository.getAllLocalPreRecceWalls();
    localResult4.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Pre-Recce wall data.',
        );
      },
      (apiData) {
        state = state.copyWith(
          allWalls: apiData,
          status: ApiStatus.success,
          allPanels: <Map<String, dynamic>>[],
        );
      },
    );
  }

  _getAllExecutionData() {
    final localResult1 = repository.getAllLocalExecutionProjects();
    localResult1.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Execution project data.',
        );
      },
      (apiData) {
        state = state.copyWith(allProjects: apiData, status: ApiStatus.success);
      },
    );

    final localResult2 = repository.getAllLocalExecutionPlans();
    localResult2.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Execution plan data.',
        );
      },
      (apiData) {
        state = state.copyWith(allPlans: apiData, status: ApiStatus.success);
      },
    );

    final localResult3 = repository.getAllLocalExecutionRooms();
    localResult3.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Execution room data.',
        );
      },
      (apiData) {
        state = state.copyWith(allRooms: apiData, status: ApiStatus.success);
      },
    );

    final localResult4 = repository.getAllLocalExecutionWalls();
    localResult4.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Execution wall data.',
        );
      },
      (apiData) {
        state = state.copyWith(allWalls: apiData, status: ApiStatus.success);
      },
    );

    final localResult5 = repository.getAllLocalExecutionPanels();
    localResult5.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Execution panel data.',
        );
      },
      (apiData) {
        state = state.copyWith(allPanels: apiData, status: ApiStatus.success);
      },
    );
  }

  _getAllPostRecceData() {
    final localResult1 = repository.getAllLocalPostRecceProjects();
    localResult1.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Post-Recce project data.',
        );
      },
      (apiData) {
        state = state.copyWith(allProjects: apiData, status: ApiStatus.success);
      },
    );

    final localResult2 = repository.getAllLocalPostReccePlans();
    localResult2.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Post-Recce plan data.',
        );
      },
      (apiData) {
        state = state.copyWith(allPlans: apiData, status: ApiStatus.success);
      },
    );

    final localResult3 = repository.getAllLocalPostRecceRooms();
    localResult3.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Post-Recce room data.',
        );
      },
      (apiData) {
        state = state.copyWith(allRooms: apiData, status: ApiStatus.success);
      },
    );

    final localResult4 = repository.getAllLocalPostRecceWalls();
    localResult4.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Post-Recce wall data.',
        );
      },
      (apiData) {
        state = state.copyWith(allWalls: apiData, status: ApiStatus.success);
      },
    );

    final localResult5 = repository.getAllLocalPostReccePanels();
    localResult5.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Post-Recce panel data.',
        );
      },
      (apiData) {
        state = state.copyWith(allPanels: apiData, status: ApiStatus.success);
      },
    );
  }
}

final raiseIssueProvider =
    StateNotifierProvider<RaiseIssueStateNotifier, RaiseIssueState>(
      (ref) => sl<RaiseIssueStateNotifier>(),
    );
