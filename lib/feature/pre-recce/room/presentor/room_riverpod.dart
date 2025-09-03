import 'dart:async';
import 'dart:io';

import 'package:can_image/core/extensions/custom_extensions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_compress/video_compress.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import '../../wall/presentor/wall_repository.dart';
import 'room_repository.dart';
import 'room_state.dart';

class RoomStateNotifier extends StateNotifier<RoomState> {
  final RoomRepository repository;
  final WallRepository wallRepository;
  final ImageVideoPicker picker;
  RoomStateNotifier({
    required this.repository,
    required this.wallRepository,
    required this.picker,
  }) : super(const RoomState());

  Subscription? _subscription;

  void goToRoomDetailPage({required Map<String, dynamic> roomData}) async {
    Head.to(AppPages.preRecceRoomDetail, arguments: roomData);
  }

  void goToWallPage({
    required Map<String, dynamic> roomData,
    required Map<String, dynamic> wallData,
  }) async {
    if (roomData["roomvideo"] == null || roomData["roomvideo"].isEmpty) {
      showCustomSnackBar(
        message: "Please upload the room video before proceeding.",
      );
      return;
    }
    Head.to(
      AppPages.preRecceWall,
      arguments: PreRecceWallPageData(roomData: roomData, wallData: wallData),
    );
  }

  void updateVideoAndThumbnailPath({
    required String thumbnailPath,
    required String videoPath,
  }) {
    state = state.copywith(thumbnailPath: thumbnailPath, videoPath: videoPath);
  }

  Future<void> deleteVideo({required Map<String, dynamic> roomData}) async {
    final File video = File(state.videoPath);
    final File thumbnail = File(state.thumbnailPath);
    if (await video.exists()) {
      video.delete();
    }
    if (await thumbnail.exists()) {
      thumbnail.delete();
    }
    final String id = roomData["mobileroomcode"];
    roomData["roomvideo"] = null;
    roomData["roomvideoThumbnail"] = "";
    final Map<String, dynamic> room = roomData;
    await storeRoom(
      id: id,
      room: room,
      addingVideo: true,
      successMessage: "Room updated – video deleted successfully.",
    );
    state = state.copywith(videoPath: "", thumbnailPath: "");
    getRoomsBySchoolID(room["schoolID"]);
  }

  void viewVideo({required String path}) {
    Head.to(AppPages.videoPlayer, arguments: VideoImageViewerData(path: path));
  }

  Future<void> pickVideo(Map<String, dynamic> roomData) async {
    state = state.copywith(uploadingVideo: true);
    try {
      _subscription = VideoCompress.compressProgress$.subscribe((progress) {
        state = state.copywith(compressionProgress: progress);
      });
      final videoPath = await picker.pickAndSaveVideo();
      if (videoPath != null) {
        final List<String> vPaths = videoPath.split(",");
        final String id = roomData["mobileroomcode"];
        roomData["roomvideo"] = vPaths[0];
        roomData["roomvideoThumbnail"] = vPaths[1];
        final Map<String, dynamic> room = roomData;
        await storeRoom(id: id, room: room, addingVideo: true);
        state = state.copywith(videoPath: vPaths[0], thumbnailPath: vPaths[1]);
        getRoomsBySchoolID(room["schoolID"]);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    } finally {
      _subscription?.unsubscribe();
      _subscription = null;
      state = state.copywith(uploadingVideo: false);
    }
  }

  void getRoomsBySchoolID(int schoolID) {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = repository.getLocalRoomsBySchoolId(schoolID);
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        state = state.copywith(rooms: apiData, status: ApiStatus.success);
      },
    );
  }

  Future<void> deleteRoom(String id) async {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = await repository.deleteLocalRoom(id);
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (_) {
        state = state.copywith(status: ApiStatus.success);
      },
    );
  }

  Future<void> deleteWall({
    required String id,
    required Map<String, dynamic> roomData,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = await repository.deleteLocalWall(id);
    await localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(
          message: failure.message ?? 'Failed to delete wall with id : $id',
        );
      },
      (_) async {
        List<String> tWallIDs = roomData["wallIDs"] as List<String>;
        tWallIDs.remove(id);
        roomData["wallIDs"] = tWallIDs;
        roomData["noofwalls"] = tWallIDs.length;
        await storeRoom(
          id: roomData["mobileroomcode"],
          room: roomData,
          addingVideo: true,
          successMessage: "Room has been updated successfully.",
        );
        getRoomsBySchoolID(roomData["schoolID"]);
        getWalls(tWallIDs);
        state = state.copywith(status: ApiStatus.success);
      },
    );
  }

  Future<List<String>> createWalls({
    required String roomID,
    required int wallNo,
    required int addedWallNos,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    List<String> wallIDs = [];
    final List<String> wallNames = ["Front", "Back", "Right", "Left"];
    for (int x = 0; x < wallNo; x++) {
      final String wallID = "WL_${DateTime.now().toUniqueID()}";
      final Map<String, dynamic> wall = {
        "roomID": roomID,
        "wallDirection": addedWallNos > 4
            ? "Wall ${addedWallNos - 3}"
            : wallNames[x + addedWallNos],
        "wallCondition": "",
        "wallExecution": true,
        "wallDXFFile": {"filePath": "", "uploadedAt": "", "serverUrl": ""},
        "wallMeasurementphoto": {
          "imagePath": "",
          "uploadedAt": "",
          "serverUrl": "",
          "isAIImage": true,
        },
        "wallPhoto": [],
        "wallHeight": null,
        "wallWidth": null,
        "wallAreaSqft": null,
        "mobilewallcode": wallID,
        "objectIDs": [],
        "isCompleted": false,
      };
      final storeResult = await repository.storeWallLocally(
        id: wallID,
        wall: wall,
      );
      storeResult.fold(
        (failure) {
          showCustomSnackBar(
            message:
                failure.message ?? 'Failed to store wall with ID : $wallID',
          );
        },
        (_) {
          wallIDs.add(wallID);
        },
      );
    }
    state = state.copywith(status: ApiStatus.initial);
    return wallIDs;
  }

  void getWalls(List<String> ids) {
    final storeResult = repository.getLocalWallsByWallIds(ids);
    storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to get walls data',
        );
      },
      (data) {
        state = state.copywith(walls: data);
      },
    );
  }

  Future<void> storeRoom({
    required String id,
    required Map<String, dynamic> room,
    bool isUpdating = false,
    bool addingVideo = false,
    String? successMessage,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    final storeResult = await repository.storeRoomLocally(id: id, room: room);
    storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to store room with ID : $id',
        );
        state = state.copywith(status: ApiStatus.error);
      },
      (_) {
        state = state.copywith(status: ApiStatus.success);
        if (!addingVideo) {
          Head.back();
        }
        showCustomSnackBar(
          message: addingVideo
              ? successMessage ?? "Room updated – video added successfully."
              : "Room has been ${isUpdating ? "updated" : "added"} successfully.",
        );
      },
    );
  }

  /// Method to uploading complete data to Server

  Future<void> _uploadAndUpdateObjectFiles({
    required Map<String, dynamic> object,
    required Map<String, dynamic> postData,
  }) async {
    final String objectID = object["mobileobstaclecode"];
    final String objectFilePath = object["obstacleimage"]?["imagePath"] ?? '';
    final String objectServerUrl = object["obstacleimage"]?["serverUrl"] ?? '';
    if (objectServerUrl.isEmpty && objectFilePath.isNotEmpty) {
      final imageResult = await repository.uploadImage(
        path: objectFilePath,
        postData: postData,
      );
      await imageResult.fold(
        (failure) {
          showCustomSnackBar(
            message: failure.message ?? 'Failed to upload object image',
          );
        },
        (apiData) async {
          final String uploadedAt = DateTime.now().toIso8601String();
          object["obstacleimage"]["uploadedAt"] = uploadedAt;
          object["obstacleimage"]["serverUrl"] =
              (apiData["data"] as List).first;
          await wallRepository.storeObjectLocally(id: objectID, object: object);
        },
      );
    } else {
      showCustomSnackBar(message: 'Please uploqad object image');
    }
  }

  Future<void> _uploadAndUpdateWallFiles({
    required Map<String, dynamic> wall,
    required Map<String, dynamic> schoolData,
    required String roomCode,
  }) async {
    final Map<String, dynamic> wallPostData = {
      'SchoolCode': schoolData["schoolCode"],
      'PlanId': schoolData["planId"],
      'ProjectCode': schoolData["projectCode"],
      'UserId': userID,
      'RoomCode': roomCode,
      'ProjectId': schoolData["projectId"],
      'WallCode': wall["mobilewallcode"],
    };
    final String wallID = wall["mobilewallcode"];
    // Uploading DXF File and Updating server url
    final String dxfFilePath = wall["wallDXFFile"]?["filePath"] ?? '';
    final String dxfServerUrl = wall["wallDXFFile"]?["serverUrl"] ?? '';
    if (dxfServerUrl.isEmpty && dxfFilePath.isNotEmpty) {
      final wallDxfResult = await repository.uploadImage(
        path: dxfFilePath,
        postData: wallPostData,
      );
      await wallDxfResult.fold(
        (dxfFailure) {
          showCustomSnackBar(
            message: dxfFailure.message ?? 'Failed to upload DXF File',
          );
        },
        (wallDXFData) async {
          final String uploadedAt = DateTime.now().toIso8601String();
          wall["wallDXFFile"]["uploadedAt"] = uploadedAt;
          wall["wallDXFFile"]["serverUrl"] =
              (wallDXFData["data"] as List).first;
          await repository.storeWallLocally(id: wallID, wall: wall);
        },
      );
    } else {
      showCustomSnackBar(
        message: 'DXF File not created for ${wall["wallDirection"]} wall',
      );
    }
    // Uploading Measurement File and Updating server url
    final String measurementFilePath =
        wall["wallMeasurementphoto"]?["imagePath"] ?? '';
    final String measurementServerUrl =
        wall["wallMeasurementphoto"]?["serverUrl"] ?? '';
    if (measurementServerUrl.isEmpty && measurementFilePath.isNotEmpty) {
      final measurementResult = await repository.uploadImage(
        path: measurementFilePath,
        postData: wallPostData,
      );
      await measurementResult.fold(
        (measurementFailure) {
          showCustomSnackBar(
            message:
                measurementFailure.message ??
                'Failed to upload measurement image',
          );
        },
        (measurementData) async {
          final String uploadedAt = DateTime.now().toIso8601String();
          wall["wallMeasurementphoto"]["uploadedAt"] = uploadedAt;
          wall["wallMeasurementphoto"]["serverUrl"] =
              (measurementData["data"] as List).first;
          await repository.storeWallLocally(id: wallID, wall: wall);
        },
      );
    } else {
      showCustomSnackBar(
        message:
            'Measurement image not found for ${wall["wallDirection"]} wall',
      );
    }
    // Uploading Wall Images and Updating server url
    List<Map<String, dynamic>> wallImages = (wall["wallPhoto"] as List)
        .map<Map<String, dynamic>>((w) => Map<String, dynamic>.from(w))
        .toList();
    for (int i = 0; i < wallImages.length; i++) {
      final String imagePath = wallImages[i]["imagePath"] ?? '';
      final String imageServerUrl = wallImages[i]["serverUrl"] ?? '';
      if (imageServerUrl.isEmpty && imagePath.isNotEmpty) {
        final wallImageResult = await repository.uploadImage(
          path: imagePath,
          postData: wallPostData,
        );
        await wallImageResult.fold(
          (wallImageFailure) {
            showCustomSnackBar(
              message:
                  wallImageFailure.message ??
                  'Failed to upload measurement image',
            );
          },
          (wallImageData) async {
            final String uploadedAt = DateTime.now().toIso8601String();
            wallImages[i]["uploadedAt"] = uploadedAt;
            wallImages[i]["serverUrl"] = (wallImageData["data"] as List).first;
            wall["wallPhoto"] = wallImages;
            await repository.storeWallLocally(id: wallID, wall: wall);
          },
        );
      } else {
        showCustomSnackBar(message: 'Wall image not found at index ${i + 1}');
      }
    }
    // Uploading objects images
    final objectResult = wallRepository.getLocalObjectsByObjectIds(
      List<String>.from(wall["objectIDs"]),
    );
    await objectResult.fold(
      (wallFailure) {
        showCustomSnackBar(
          message: wallFailure.message ?? 'Failed to get wall objects',
        );
      },
      (objects) async {
        if (objects.any((w) => !w["isCompleted"])) {
          showCustomSnackBar(message: "All object details are not completed");
          return;
        }
        for (Map<String, dynamic> object in objects) {
          await _uploadAndUpdateObjectFiles(
            object: object,
            postData: wallPostData,
          );
        }
      },
    );
  }

  Future<void> _uploadAndUpdateRoomFiles({
    required String roomID,
    required Map<String, dynamic> schoolData,
  }) async {
    final storeResult = repository.getLocalRoomByRoomId(roomID);
    await storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to get room data',
        );
      },
      (room) async {
        if (room["roomvideo"] == null || room["roomvideo"].isEmpty) {
          showCustomSnackBar(message: 'Upload room video.');
          return;
        } else if (room["serverUrl"] == null || room["serverUrl"].isEmpty) {
          final Map<String, dynamic> postData = {
            'SchoolCode': schoolData["schoolCode"],
            'PlanId': schoolData["planId"],
            'ProjectCode': schoolData["projectCode"],
            'UserId': userID,
            'RoomCode': room["mobileroomcode"],
            'ProjectId': schoolData["projectId"],
          };
          final roomVidResult = await repository.uploadVideo(
            path: room["roomvideo"],
            postData: postData,
          );
          await roomVidResult.fold(
            (vidFailure) {
              showCustomSnackBar(
                message: vidFailure.message ?? 'Failed to upload video',
              );
            },
            (roomVidData) async {
              final String uploadedAt = DateTime.now().toIso8601String();
              room["uploadedAt"] = uploadedAt;
              room["serverUrl"] = (roomVidData["data"] as List).first;
              await repository.storeRoomLocally(
                id: room["mobileroomcode"],
                room: room,
              );
            },
          );
        }
        final wallResult = repository.getLocalWallsByWallIds(
          List<String>.from(room["wallIDs"]),
        );
        await wallResult.fold(
          (wallFailure) {
            showCustomSnackBar(
              message: wallFailure.message ?? 'Failed to get Walls',
            );
          },
          (walls) async {
            if (walls.any((w) => !w["isCompleted"])) {
              showCustomSnackBar(message: "All wall details are not completed");
              return;
            }
            for (Map<String, dynamic> wall in walls) {
              await _uploadAndUpdateWallFiles(
                wall: wall,
                schoolData: schoolData,
                roomCode: room["mobileroomcode"],
              );
            }
          },
        );
      },
    );
  }

  Future<void> postCompleteData({
    required String roomID,
    required Map<String, dynamic> schoolData,
  }) async {
    await _uploadAndUpdateRoomFiles(roomID: roomID, schoolData: schoolData);
    Map<String, dynamic> completeData = {};
    bool hasError = false;
    final storeResult = repository.getLocalRoomByRoomId(roomID);
    storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to get room data',
        );
      },
      (data) {
        completeData = data;
      },
    );
    final storeWallsResult = repository.getLocalWallsByWallIds(
      completeData["wallIDs"],
    );
    storeWallsResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to get walls data',
        );
      },
      (walls) {
        if (walls.any((w) => !w["isCompleted"])) {
          showCustomSnackBar(message: "All wall details are not completed");
          hasError = true;
          return;
        }
        for (Map<String, dynamic> wall in walls) {
          final storeObjectResult = wallRepository.getLocalObjectsByObjectIds(
            List<String>.from(wall["objectIDs"]),
          );
          storeObjectResult.fold(
            (failure) {
              showCustomSnackBar(
                message: failure.message ?? 'Failed to get objects data',
              );
            },
            (objects) {
              wall["objects"] = objects;
            },
          );
        }
        completeData["walls"] = walls;
      },
    );
    if (!hasError) {
      // CustomLogger.pP(completeData);
      // await _uploadFiles(roomData: completeData, schoolData: schoolData);
    }
  }

  @override
  void dispose() {
    print("Disposing Room State");
    super.dispose();
  }
}

final roomProvider = StateNotifierProvider<RoomStateNotifier, RoomState>(
  (ref) => sl<RoomStateNotifier>(),
);
