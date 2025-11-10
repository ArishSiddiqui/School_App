import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/logManager/log_manager.dart';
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
        getObjectsByIds(List<String>.from(data["objectIDs"]));
        state = state.copywith(
          status: ApiStatus.success,
          wallImages: wallImages,
          height: data["wallHeight"],
          width: data["wallWidth"],
          isAIImage: data["wallMeasurementphoto"]["isAIImage"],
          measurementImagePath: data["wallMeasurementphoto"]["isAIImage"]
              ? ""
              : data["wallMeasurementphoto"]["imagePath"],
        );
      },
    );
  }

  void updateAIImageValue(bool? val) {
    state = state.copywith(isAIImage: val);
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
        showCustomSnackBar(
          message: 'Wall details have been successfully updated.',
        );
      },
    );
  }

  Future<String?> _saveAIImage({
    required GlobalKey widgetKey,
    required String folderAppendedPath,
  }) async {
    try {
      // Deleting Manually Upload Measurement Image
      await _deleteMeasurementImage();
      // Find the RenderRepaintBoundary
      RenderRepaintBoundary boundary =
          widgetKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      // Convert to image
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      Uint8List pngBytes = byteData!.buffer.asUint8List();
      // Save file
      String? imgPath = await picker.saveAIImage(
        bytes: pngBytes,
        dimensions: "${state.height.toString()}x${state.width.toString()}",
        appendedPath: folderAppendedPath,
      );
      return imgPath;
    } catch (e) {
      showCustomSnackBar(message: "Error while creating AI Image");
      return null;
    }
  }

  Future<String?> _saveAIImageWD({
    required GlobalKey widgetKey,
    required String folderAppendedPath,
  }) async {
    try {
      // Find the RenderRepaintBoundary
      RenderRepaintBoundary boundary =
          widgetKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      // Convert to image
      ui.Image image = await boundary.toImage(pixelRatio: 20.0);
      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      Uint8List pngBytes = byteData!.buffer.asUint8List();
      // Save file
      String? imgPath = await picker.saveAIImage(
        bytes: pngBytes,
        dimensions: "${state.height.toString()}x${state.width.toString()}_WD",
        appendedPath: folderAppendedPath,
      );
      return imgPath;
    } catch (e) {
      showCustomSnackBar(
        message: "Error while creating AI Image with Dimension",
      );
      return null;
    }
  }

  Future<String?> _createDXFFile({required String folderAppendedPath}) async {
    // DXF Header
    StringBuffer dxf = StringBuffer();
    dxf.writeln("0");
    dxf.writeln("SECTION");
    dxf.writeln("2");
    dxf.writeln("HEADER");
    dxf.writeln("9");
    dxf.writeln("\$ACADVER");
    dxf.writeln("1");
    dxf.writeln("AC1009"); // DXF version
    dxf.writeln("0");
    dxf.writeln("ENDSEC");

    // Begin Entities Section
    dxf.writeln("0");
    dxf.writeln("SECTION");
    dxf.writeln("2");
    dxf.writeln("ENTITIES");

    // Draw Outer Wall Rectangle
    dxf.writeln(_drawRectangle(0, 0, state.width ?? 0.0, state.height ?? 0.0));

    // Draw Objects inside
    for (var obj in state.objects) {
      double x = obj["left"];
      double y = obj["bottom"];
      double objWidth = obj["Width"];
      double objHeight = obj["height"];

      dxf.writeln(_drawRectangle(x, y, objWidth, objHeight));
    }

    // End Entities Section
    dxf.writeln("0");
    dxf.writeln("ENDSEC");
    dxf.writeln("0");
    dxf.writeln("EOF");

    final String? path = await picker.createAndSaveDXF(
      content: dxf.toString(),
      appendedPath: folderAppendedPath,
    );
    return path;
  }

  /// Function to draw rectangle in DXF format
  String _drawRectangle(double x, double y, double width, double height) {
    StringBuffer rect = StringBuffer();

    rect.writeln("0");
    rect.writeln("LWPOLYLINE");
    rect.writeln("8"); // Layer name
    rect.writeln("0"); // Default layer
    rect.writeln("90");
    rect.writeln("4"); // 4 vertices
    rect.writeln("70");
    rect.writeln("1"); // Closed polyline

    // Points (x, y)
    rect.writeln("10");
    rect.writeln(x);
    rect.writeln("20");
    rect.writeln(y);

    rect.writeln("10");
    rect.writeln(x + width);
    rect.writeln("20");
    rect.writeln(y);

    rect.writeln("10");
    rect.writeln(x + width);
    rect.writeln("20");
    rect.writeln(y + height);

    rect.writeln("10");
    rect.writeln(x);
    rect.writeln("20");
    rect.writeln(y + height);

    return rect.toString();
  }

  Future<void> updateAdditionalWallData({
    required GlobalKey widgetKey,
    required GlobalKey wDWidgetKey,
    required Map<String, dynamic> wallData,
    required String folderAppendedPath,
  }) async {
    state = state.copywith(savingDataLocally: true);
    if (!state.isAIImage && state.measurementImagePath.isEmpty) {
      showCustomSnackBar(
        message:
            'Upload the measurement image before proceeding with the update.',
      );
      state = state.copywith(status: ApiStatus.initial);
      return;
    }
    if (wallData["wallMeasurementphoto"]["imagePath"] != null ||
        wallData["wallMeasurementphoto"]["imagePath"].isNotEmpty) {
      final File img = File(wallData["wallMeasurementphoto"]["imagePath"]);
      if (await img.exists()) {
        await img.delete();
      }
    }
    if (wallData["wallDimesionPhoto"]?["imagePath"] != null ||
        (wallData["wallDimesionPhoto"]?["imagePath"].isNotEmpty ?? false)) {
      final File img = File(wallData["wallDimesionPhoto"]["imagePath"]);
      if (await img.exists()) {
        await img.delete();
      }
    }
    if (wallData["wallDXFFile"]["filePath"] != null ||
        wallData["wallDXFFile"]["filePath"].isNotEmpty) {
      final File dxf = File(wallData["wallDXFFile"]["filePath"]);
      if (await dxf.exists()) {
        await dxf.delete();
      }
    }
    final String? aiImagePath = state.isAIImage
        ? await _saveAIImage(
            widgetKey: widgetKey,
            folderAppendedPath: folderAppendedPath,
          )
        : state.measurementImagePath;
    final String? aiImageWDPath = state.isAIImage
        ? await _saveAIImageWD(
            widgetKey: wDWidgetKey,
            folderAppendedPath: folderAppendedPath,
          )
        : null;
    final String? dxfPath = await _createDXFFile(
      folderAppendedPath: folderAppendedPath,
    );
    if (aiImagePath != null) {
      wallData["wallMeasurementphoto"] = {
        "imagePath": aiImagePath,
        "uploadedAt": "",
        "serverUrl": "",
        "isAIImage": state.isAIImage,
      };
    } else {
      showCustomSnackBar(
        message: 'Failed to create and save the wall AI image.',
      );
    }
    if (dxfPath != null) {
      wallData["wallDXFFile"] = {
        "filePath": dxfPath,
        "uploadedAt": "",
        "serverUrl": "",
      };
    } else {
      showCustomSnackBar(message: 'Failed to create and save the DXF file.');
    }
    wallData["wallDimesionPhoto"] = {
      "imagePath": aiImageWDPath ?? "",
      "uploadedAt": "",
      "serverUrl": "",
    };
    final bool isCompleted = aiImagePath != null && dxfPath != null;
    wallData["isCompleted"] = isCompleted;
    wallData["completedAt"] = isCompleted
        ? DateTime.now().toIso8601String()
        : null;
    LogManager.traceEvent(
      gesture,
      "User updated complete wall data on Add Obstacle page.",
    );
    await updateWallData(id: wallData["mobilewallcode"], wall: wallData);
    state = state.copywith(savingDataLocally: false);
  }

  Future<void> addObject({
    required String id,
    required Map<String, dynamic> object,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    final storeResult = await repository.storeObjectLocally(
      id: id,
      object: object,
    );
    storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to store object with ID : $id',
        );
        state = state.copywith(status: ApiStatus.error);
      },
      (_) {
        state = state.copywith(status: ApiStatus.success);
      },
    );
  }

  Future<void> deleteObject({
    required Map<String, dynamic> object,
    required Map<String, dynamic> wallData,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    LogManager.traceEvent(
      gesture,
      "User deleted a wall obstacle on the Add Obstacle page.",
    );
    final storeResult = await repository.deleteLocalObject(
      object["mobileobstaclecode"],
    );
    await storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message:
              failure.message ??
              'Failed to delete object with ID : ${object["mobileobstaclecode"]}',
        );
        state = state.copywith(status: ApiStatus.error);
      },
      (_) async {
        List<String> objectIds = wallData["objectIDs"];
        objectIds.remove(object["mobileobstaclecode"]);
        wallData["objectIDs"] = objectIds;
        await updateWallData(id: wallData["mobilewallcode"], wall: wallData);
        state = state.copywith(status: ApiStatus.success);
      },
    );
  }

  void getObjectsByIds(List<String> ids) {
    final storeResult = repository.getLocalObjectsByObjectIds(ids);
    storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to get objects data',
        );
      },
      (data) {
        state = state.copywith(objects: data);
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
    final double roundedArea = double.parse(area.toStringAsFixed(3));
    state = state.copywith(area: roundedArea, height: dHeight, width: dWidth);
  }

  void updateIsExecutable(bool? value) {
    state = state.copywith(isExecutable: value);
  }

  Future<void> pickImage({required String folderAppendedPath}) async {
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
        state = state.copywith(wallImages: images);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    }
  }

  Future<void> pickMeasurementImage({
    required String folderAppendedPath,
  }) async {
    try {
      final String? imagePath = await picker.pickAndSaveImage(
        appendedPath: folderAppendedPath,
      );
      if (imagePath != null) {
        await _deleteMeasurementImage();
        state = state.copywith(measurementImagePath: imagePath);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    }
  }

  Future<void> _deleteMeasurementImage() async {
    if (state.measurementImagePath.isNotEmpty) {
      final File file = File(state.measurementImagePath);
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  Future<String?> pickObjectImage({required String folderAppendedPath}) async {
    try {
      final String? imagePath = await picker.pickAndSaveImage(
        appendedPath: folderAppendedPath,
      );
      return imagePath;
    } catch (e) {
      showCustomSnackBar(message: e.toString());
      return null;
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

  Future<void> deleteObjectImage(String path) async {
    try {
      final File file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    }
  }

  void goToAddObjectPage({
    required Map<String, dynamic> wallData,
    required bool isSynced,
    required String folderAppendedPath,
  }) {
    final double? area = state.area;
    if (area == null || area <= 0.0) {
      showCustomSnackBar(
        message: 'Please enter a valid height and width for the wall.',
      );
      return;
    }
    Head.to(
      AppPages.addWallObject,
      arguments: PreRecceAddObjectPageData(
        wallData: wallData,
        isSynced: isSynced,
        folderAppendedPath: folderAppendedPath,
      ),
    );
  }

  void goToImageViewerPage(String imgPath) {
    Head.to(
      AppPages.imageViewer,
      arguments: VideoImageViewerData(path: imgPath, isNetwork: false),
    );
  }
}

final wallProvider = StateNotifierProvider<WallStateNotifier, WallState>(
  (ref) => sl<WallStateNotifier>(),
);
