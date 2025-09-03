import 'dart:async';
import 'dart:io';

import 'package:can_image/core/extensions/custom_extensions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_compress/video_compress.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/custom/custom.dart';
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

  Future<void> _uploadFiles({
    required Map<String, dynamic> roomData,
    required Map<String, dynamic> schoolData,
  }) async {
    Map<String, dynamic> postData = {
      'SchoolCode': schoolData["schoolCode"],
      'PlanId': schoolData["planId"],
      'ProjectCode': schoolData["projectCode"],
      'UserId': tempUserID,
      'RoomCode': roomData["mobileroomcode"],
      'ProjectId': schoolData["projectId"],
    };
    if (roomData["serverUrl"] == null || roomData["serverUrl"].isEmpty) {
      final result = await repository.uploadVideo(
        path: roomData["serverUrl"],
        postData: postData,
      );
      result.fold(
        (failure) {
          showCustomSnackBar(
            message: failure.message ?? 'Failed to upload video',
          );
        },
        (data) {
          final String uploadedAt = DateTime.now().toIso8601String();
          roomData["uploadedAt"] = uploadedAt;
          // roomData["serverUrl"] = uploadedAt;
        },
      );
    }
  }

  Future<void> _uploadFilesAndUpdate({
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
            'UserId': tempUserID,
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
              // roomData["serverUrl"] = uploadedAt;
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
            for (Map<String, dynamic> wall in walls) {
              if (wall["wallDXFFile"]["serverUrl"] == null ||
                  wall["wallDXFFile"]["serverUrl"].isEmpty) {
                final Map<String, dynamic> postData = {
                  'SchoolCode': schoolData["schoolCode"],
                  'PlanId': schoolData["planId"],
                  'ProjectCode': schoolData["projectCode"],
                  'UserId': tempUserID,
                  'RoomCode': room["mobileroomcode"],
                  'ProjectId': schoolData["projectId"],
                };
                // final wallImgResult = await repository.uploadImage(
                //   // path: path,
                //   postData: postData,
                // );
              }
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
    CustomLogger.pP(schoolData);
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
