import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/custom/custom.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/logManager/log_manager.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'post_recce_wall_repository.dart';
import 'post_recce_wall_state.dart';

class PostRecceWallStateNotifier extends StateNotifier<PostRecceWallState> {
  final PostRecceWallRepository repository;
  final ImageVideoPicker picker;
  PostRecceWallStateNotifier({required this.repository, required this.picker})
    : super(const PostRecceWallState());

  void getWallData({required String wallID}) {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = repository.getLocalWallById(wallID);
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (data) {
        CustomLogger.pP(data, message: "Wall Data");
        final List<Map<String, dynamic>> wallImages =
            ((data["wallPhoto"] ?? []) as List)
                .map<Map<String, dynamic>>((w) => Map<String, dynamic>.from(w))
                .toList();
        _getPanelsByIds(List<String>.from(data["panelIDs"]));
        state = state.copywith(
          status: ApiStatus.success,
          wallImages: wallImages,
        );
      },
    );
  }

  Future<void> _updateWallData({
    required String id,
    required Map<String, dynamic> wall,
    bool showSnackBar = true,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = await repository.updateWallLocally(id: id, wall: wall);
    await localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) async {
        getWallData(wallID: id);
        state = state.copywith(status: ApiStatus.success);
        if (showSnackBar) {
          showCustomSnackBar(
            message: 'Wall details have been successfully updated.',
          );
        }
      },
    );
  }

  Future<void> updatePanel({required String id, required String wallID}) async {
    state = state.copywith(status: ApiStatus.loading);
    if (state.panelImages.length < 2) {
      showCustomSnackBar(
        message: "Please upload at least 2 panel images to continue.",
      );
      state = state.copywith(status: ApiStatus.initial);
      return;
    }
    final Map<String, dynamic> panelAdditionalData = {
      "remark": state.selectedConditions,
      "panelImagesToUpload": state.panelImages,
      "isCompleted": true,
    };
    LogManager.traceEvent(
      gesture,
      "User completed and updated panel data in Post Recce Flow.",
    );
    final storeResult = await repository.updatePanelLocally(
      id: id,
      panel: panelAdditionalData,
    );
    storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to update panel with ID : $id',
        );
        state = state.copywith(status: ApiStatus.error);
      },
      (_) {
        showCustomSnackBar(
          message: "Panel details have been updated successfully.",
        );
        state = state.copywith(status: ApiStatus.success);
        getWallData(wallID: wallID);
      },
    );
  }

  void _getPanelsByIds(List<String> ids) {
    final storeResult = repository.getLocalPanelsByPanelIds(ids);
    storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to get objects data',
        );
      },
      (data) {
        state = state.copywith(panels: data);
      },
    );
  }

  Future<void> pickWallImage({
    required String wallID,
    required String folderAppendedPath,
  }) async {
    if (state.panels.any((p) => (p["isCompleted"] ?? false) == false)) {
      showCustomSnackBar(
        message: "Please complete all panel details before continuing.",
      );
      return;
    }
    try {
      final String? imagePath = await picker.pickAndSaveImage(
        appendedPath: folderAppendedPath,
      );
      if (imagePath != null) {
        final Map<String, dynamic> imageData = {
          "imagePath": imagePath,
          "uploadedAt": "",
          "serverUrl": "",
        };
        List<Map<String, dynamic>> images = List<Map<String, dynamic>>.from(
          state.wallImages,
        );
        images.add(imageData);
        final bool isCompleted = images.length >= 2;
        final Map<String, dynamic> wallData = {
          "wallPhoto": images,
          "isCompleted": isCompleted,
          "completedAt": isCompleted ? DateTime.now().toIso8601String() : null,
        };
        await _updateWallData(id: wallID, wall: wallData);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    }
  }

  Future<void> updateLengthOfWire({
    required String id,
    required String wireLength,
  }) async {
    final Map<String, dynamic> wireData = {"wireLength": wireLength};
    await _updateWallData(id: id, wall: wireData);
  }

  Future<void> pickPanelImage({required String folderAppendedPath}) async {
    try {
      final String? imagePath = await picker.pickAndSaveImage(
        appendedPath: folderAppendedPath,
      );
      if (imagePath != null) {
        final Map<String, dynamic> imageData = {
          "imagePath": imagePath,
          "uploadedAt": "",
          "serverUrl": "",
        };
        List<Map<String, dynamic>> images = List<Map<String, dynamic>>.from(
          state.panelImages,
        );
        images.add(imageData);
        updatePanelImages(images);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    }
  }

  Future<void> deleteWallImage({required String id, required int index}) async {
    try {
      List<Map<String, dynamic>> images = List<Map<String, dynamic>>.from(
        state.wallImages,
      );
      final File file = File(images[index]["imagePath"]);
      if (await file.exists()) {
        await file.delete();
      }
      images.removeAt(index);
      final bool isCompleted = images.length >= 2;
      final Map<String, dynamic> wallData = {
        "wallPhoto": images,
        "isCompleted": isCompleted,
        "completedAt": isCompleted ? DateTime.now().toIso8601String() : null,
      };
      _updateWallData(id: id, wall: wallData);
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    }
  }

  Future<void> deletePanelImage({required int index}) async {
    try {
      List<Map<String, dynamic>> images = List<Map<String, dynamic>>.from(
        state.panelImages,
      );
      final File file = File(images[index]["imagePath"]);
      if (await file.exists()) {
        await file.delete();
      }
      images.removeAt(index);
      updatePanelImages(images);
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    }
  }

  void updateSelectedCondition(List<Map<String, dynamic>> conditions) {
    state = state.copywith(selectedConditions: conditions);
  }

  void updatePanelImages(List<Map<String, dynamic>> images) {
    state = state.copywith(panelImages: images);
  }

  void updateUploadedPanelImages(List<String> images) {
    state = state.copywith(uploadedPanelImages: images);
  }

  Future<void> goToPanelPage({
    required Map<String, dynamic> wallData,
    required Map<String, dynamic> panelData,
    required bool isSynced,
    required String folderAppendedPath,
  }) async {
    await Head.to(
      AppPages.postReccePanel,
      arguments: ExecutionPanelPageData(
        wallData: wallData,
        panelData: panelData,
        isSynced: isSynced,
        folderAppendedPath: folderAppendedPath,
      ),
    );
    if (wallData["startedAt"] == null) {
      wallData["startedAt"] =
          wallData["startedAt"] ?? DateTime.now().toIso8601String();
      final String wallID = wallData["wallId"].toString();
      await _updateWallData(id: wallID, wall: wallData, showSnackBar: false);
    }
  }

  void goToImageViewerPage(String imgPath, {bool? isNetwork}) {
    Head.to(
      AppPages.imageViewer,
      arguments: VideoImageViewerData(
        path: imgPath,
        isNetwork: isNetwork ?? false,
      ),
    );
  }

  void goToVideoViewerPage(String filePath) {
    Head.to(
      AppPages.videoPlayer,
      arguments: VideoImageViewerData(path: filePath),
    );
  }
}

final postRecceWallProvider =
    StateNotifierProvider<PostRecceWallStateNotifier, PostRecceWallState>(
      (ref) => sl<PostRecceWallStateNotifier>(),
    );
