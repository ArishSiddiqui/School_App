import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'wall_repository.dart';
import 'wall_state.dart';

class WallStateNotifier extends StateNotifier<WallState> {
  final WallRepository repository;
  final ImageVideoPicker picker;
  WallStateNotifier({required this.repository, required this.picker})
    : super(const WallState());

  Future<void> getWallData({required String wallID}) async {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = repository.getLocalWallById(wallID);
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (data) {
        updateIsExecutable(data["wallExecution"] as bool);
        calculateArea(
          height: data["wallHeight"]?.toString() ?? "",
          width: data["wallWidth"]?.toString() ?? "",
        );
        final List<Map<String, dynamic>> wallImages =
            (data["wallPhoto"] as List)
                .map<Map<String, dynamic>>((w) => Map<String, dynamic>.from(w))
                .toList();
        state = state.copywith(
          status: ApiStatus.success,
          wallImages: wallImages,
          height: data["wallHeight"],
          width: data["wallWidth"],
        );
      },
    );
  }

  Future<void> updateWallData({
    required String id,
    required Map<String, dynamic> wall,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = await repository.updateLocalWallById(
      id: id,
      wall: wall,
    );
    await localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) async {
        await getWallData(wallID: id);
        state = state.copywith(status: ApiStatus.success);
      },
    );
  }

  void calculateArea({String? height, String? width}) {
    if (height == null || width == null || height.isEmpty || width.isEmpty) {
      state = state.copywith(area: 0.0);
      return;
    }
    final double dHeight = double.parse(height);
    final double dWidth = double.parse(width);
    final double area = (dHeight * dWidth) / 144;
    state = state.copywith(area: area, height: dHeight, width: dWidth);
  }

  void updateIsExecutable(bool? value) {
    state = state.copywith(isExecutable: value);
  }

  Future<void> pickImage() async {
    try {
      final String? imagePath = await picker.pickAndSaveImage();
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
        state = state.copywith(wallImages: images);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    }
  }

  Future<void> deleteImage(int index) async {
    try {
      List<Map<String, dynamic>> images = List<Map<String, dynamic>>.from(
        state.wallImages,
      );
      final File file = File(images[index]["imagePath"]);
      if (await file.exists()) {
        await file.delete();
      }
      images.removeAt(index);
      state = state.copywith(wallImages: images);
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    }
  }

  void goToAddObjectPage() {
    final double? area = state.area;
    if (area == null || area <= 0.0) {
      showCustomSnackBar(
        message: 'Please enter a valid height and width for the wall.',
      );
      return;
    }
    Head.to(AppPages.addWallObject);
  }
}

final wallProvider = StateNotifierProvider<WallStateNotifier, WallState>(
  (ref) => sl<WallStateNotifier>(),
);
