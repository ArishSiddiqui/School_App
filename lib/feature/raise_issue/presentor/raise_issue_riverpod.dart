import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
// import 'package:video_compress/video_compress.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/networkChecker/network_checker.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import '../../../config/navigation/navigator.dart';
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

  Future<void> uploadIssue({
    required String description,
    required String date,
  }) async {
    state = state.copyWith(status: ApiStatus.loading);
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      final Map<String, dynamic> issueData = {
        "assignDepartment": state.department ?? "",
        "date": date,
        "feature": state.feature ?? "",
        "project": state.project ?? "",
        "school": state.plan ?? "",
        "room": state.room ?? "",
        "wall": state.wall ?? "",
        "panel": state.panel ?? "",
        "description": description,
        "filePath": state.filePath ?? "",
      };
      CustomLogger.pP(issueData);
    } else {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
    state = state.copyWith(status: ApiStatus.initial);
  }

  Future<void> pickFile({required String name}) async {
    Head.back();
    state = state.copyWith(pickingFile: true);
    final String? filePath = await _pickMediaByName(name);
    if (filePath != null) {
      state = state.copyWith(
        filePath: filePath,
        pickingFile: false,
        isVideFile: name == "camera_video" || name == "gallery_video",
      );
    } else {
      state = state.copyWith(pickingFile: false);
      showCustomSnackBar(message: 'Failed to pick file. Please try again.');
    }
  }

  void clearFile() {
    state = state.copyWith(filePath: "", isVideFile: false);
  }

  void goToFileViewerPage() {
    Head.to(
      state.isVideFile ? AppPages.videoPlayer : AppPages.imageViewer,
      arguments: VideoImageViewerData(path: state.filePath ?? ""),
    );
  }

  Future<String?> _pickMediaByName(String name) async {
    switch (name) {
      case 'camera_image':
        return await picker.pickImage(source: ImageSource.camera);
      case 'gallery_image':
        return await picker.pickImage(source: ImageSource.gallery);
      case 'camera_video':
        return await picker.pickVideo(source: ImageSource.camera);
      case 'gallery_video':
        return await picker.pickVideo(source: ImageSource.gallery);
      default:
        return null;
    }
  }

  void updateFeature(String? feature) {
    state = state.copyWith(feature: feature, loadingData: true);
    if (feature == "Pre Recce") {
      _getAllPreRecceData();
    } else if (feature == "Execution") {
      _getAllExecutionData();
    } else if (feature == "Post Recce") {
      _getAllPostRecceData();
    } else if (feature == "Other") {
      _getAllOtherData();
    }
    state = state.copyWith(loadingData: false);
  }

  void updateProject(Map<String, dynamic>? project) {
    final List<Map<String, dynamic>> filteredPlans = state.allPlans
        .where((p) => p["projectId"] == project?["projectId"])
        .toList();
    state = state.copyWith(project: project, filteredPlans: filteredPlans);
  }

  void updatePlan(Map<String, dynamic>? plan) {
    final List<int> roomIDs = (plan?["roomIDs"] ?? [])
        .map<int>((id) => int.parse(id))
        .toList();
    List<Map<String, dynamic>> filteredRooms = <Map<String, dynamic>>[];
    if (state.feature == "Pre Recce") {
      filteredRooms = state.allRooms
          .where((r) => r["schoolID"] == plan?["schoolId"])
          .toList();
    } else {
      for (int id in roomIDs) {
        final Map<String, dynamic> room = state.allRooms.firstWhere(
          (r) => r["roomId"] == id,
          orElse: () => {},
        );
        if (room.isNotEmpty) {
          filteredRooms.add(room);
        }
      }
    }
    state = state.copyWith(plan: plan, filteredRooms: filteredRooms);
  }

  void updateRoom(Map<String, dynamic>? room) {
    final List<String> wallIDs = List<String>.from(room?["wallIDs"] ?? []);
    List<Map<String, dynamic>> filteredWalls = <Map<String, dynamic>>[];
    for (String id in wallIDs) {
      final Map<String, dynamic> wall = state.allWalls.firstWhere(
        (w) => state.feature == "Pre Recce"
            ? w["mobilewallcode"] == id
            : w["wallId"] == int.parse(id),
        orElse: () => {},
      );
      if (wall.isNotEmpty) {
        filteredWalls.add(wall);
      }
    }
    state = state.copyWith(room: room, filteredWalls: filteredWalls);
  }

  void updateWall(Map<String, dynamic>? wall) {
    if (state.feature == "Pre Recce") {
      state = state.copyWith(
        wall: wall,
        filteredPanels: <Map<String, dynamic>>[],
      );
      return;
    }
    final List<String> panelIDs = List<String>.from(wall?["panelIDs"] ?? []);
    List<Map<String, dynamic>> filteredPanels = <Map<String, dynamic>>[];
    for (String id in panelIDs) {
      final Map<String, dynamic> panel = state.allPanels.firstWhere(
        (w) => w["panelId"] == int.parse(id),
        orElse: () => {},
      );
      if (panel.isNotEmpty) {
        filteredPanels.add(panel);
      }
    }
    state = state.copyWith(wall: wall, filteredPanels: filteredPanels);
  }

  void updatePanel(Map<String, dynamic>? panel) {
    state = state.copyWith(panel: panel);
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
        state = state.copyWith(
          allPlans: apiData,
          status: ApiStatus.success,
          filteredPlans: <Map<String, dynamic>>[],
        );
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
        state = state.copyWith(
          allRooms: apiData,
          status: ApiStatus.success,
          filteredRooms: <Map<String, dynamic>>[],
        );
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
          filteredPanels: <Map<String, dynamic>>[],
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
        state = state.copyWith(
          allPlans: apiData,
          status: ApiStatus.success,
          filteredPlans: <Map<String, dynamic>>[],
        );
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
        state = state.copyWith(
          allRooms: apiData,
          status: ApiStatus.success,
          filteredRooms: <Map<String, dynamic>>[],
        );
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
        state = state.copyWith(
          allWalls: apiData,
          status: ApiStatus.success,
          filteredWalls: <Map<String, dynamic>>[],
        );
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
        state = state.copyWith(
          allPanels: apiData,
          status: ApiStatus.success,
          filteredPanels: <Map<String, dynamic>>[],
        );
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
        state = state.copyWith(
          allPlans: apiData,
          status: ApiStatus.success,
          filteredPlans: <Map<String, dynamic>>[],
        );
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
        state = state.copyWith(
          allRooms: apiData,
          status: ApiStatus.success,
          filteredRooms: <Map<String, dynamic>>[],
        );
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
        state = state.copyWith(
          allWalls: apiData,
          status: ApiStatus.success,
          filteredWalls: <Map<String, dynamic>>[],
        );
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
        state = state.copyWith(
          allPanels: apiData,
          status: ApiStatus.success,
          filteredPanels: <Map<String, dynamic>>[],
        );
      },
    );
  }

  _getAllOtherData() {
    final localResult1 = repository.getAllLocalOtherProjects();
    localResult1.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Other project data.',
        );
      },
      (apiData) {
        state = state.copyWith(allProjects: apiData, status: ApiStatus.success);
      },
    );

    final localResult2 = repository.getAllLocalOtherPlans();
    localResult2.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Other plan data.',
        );
      },
      (apiData) {
        state = state.copyWith(
          allPlans: apiData,
          status: ApiStatus.success,
          filteredPlans: <Map<String, dynamic>>[],
        );
      },
    );

    final localResult3 = repository.getAllLocalOtherRooms();
    localResult3.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Other room data.',
        );
      },
      (apiData) {
        state = state.copyWith(
          allRooms: apiData,
          status: ApiStatus.success,
          filteredRooms: <Map<String, dynamic>>[],
        );
      },
    );

    final localResult4 = repository.getAllLocalOtherWalls();
    localResult4.fold(
      (failure) {
        state = state.copyWith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load Other wall data.',
        );
      },
      (apiData) {
        state = state.copyWith(
          allWalls: apiData,
          status: ApiStatus.success,
          filteredWalls: <Map<String, dynamic>>[],
          allPanels: <Map<String, dynamic>>[],
          filteredPanels: <Map<String, dynamic>>[],
        );
      },
    );
  }

  Future<void> getAllRaisedIssue() async {
    final issueResult = await repository.getAllRaisedIssue();
    issueResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to load raised issues.',
        );
      },
      (data) {
        state = state.copyWith(raisedIssue: data);
      },
    );
  }

  Future<void> refreshIssue() async {
    state = state.copyWith(refreshing: true);
    await getAllRaisedIssue();
    state = state.copyWith(refreshing: false);
  }
}

final raiseIssueProvider =
    StateNotifierProvider<RaiseIssueStateNotifier, RaiseIssueState>(
      (ref) => sl<RaiseIssueStateNotifier>(),
    );

final getRaisedIssueProvider = FutureProvider(
  (ref) => ref.read(raiseIssueProvider.notifier).getAllRaisedIssue(),
);
