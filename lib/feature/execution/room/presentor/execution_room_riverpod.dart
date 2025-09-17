import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_compress/video_compress.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'execution_room_repository.dart';
import 'execution_room_state.dart';

class ExecutionRoomStateNotifier extends StateNotifier<ExecutionRoomState> {
  final ExecutionRoomRepository repository;
  final ImageVideoPicker picker;
  ExecutionRoomStateNotifier({required this.repository, required this.picker})
    : super(const ExecutionRoomState());

  Subscription? _subscription;

  void goToRoomDetailPage({required Map<String, dynamic> roomData}) async {
    Head.to(AppPages.executionRoomDetail, arguments: roomData);
  }

  void goToWallPage({
    required Map<String, dynamic> roomData,
    required Map<String, dynamic> wallData,
  }) async {
    if (state.preVideoPath.isEmpty) {
      showCustomSnackBar(
        message: "Please upload the Pre Room video before proceeding.",
      );
      return;
    }
    Head.to(
      AppPages.executionWall,
      arguments: PreRecceWallPageData(roomData: roomData, wallData: wallData),
    );
  }

  void viewVideo({required String path}) {
    Head.to(AppPages.videoPlayer, arguments: VideoImageViewerData(path: path));
  }

  Future<void> pickPreVideo(String id) async {
    state = state.copywith(uploadingPreVideo: true);
    try {
      _subscription = VideoCompress.compressProgress$.subscribe((progress) {
        state = state.copywith(preCompressionProgress: progress);
      });
      final videoPath = await picker.pickAndSaveVideo();
      if (videoPath != null) {
        final List<String> vPaths = videoPath.split(",");
        if (state.preVideoPath.isNotEmpty) {
          final File video = File(state.preVideoPath);
          if (await video.exists()) {
            await video.delete();
          }
        }
        if (state.preThumbnailPath.isNotEmpty) {
          final File thumbnail = File(state.preThumbnailPath);
          if (await thumbnail.exists()) {
            await thumbnail.delete();
          }
        }
        final Map<String, dynamic> preVideoData = {
          "preRoomVideo": {
            "videoPath": vPaths[0],
            "thumbnailPath": vPaths[1],
            "uploadedAt": "",
            "serverUrl": "",
          },
        };
        await _updateRoom(id: id, room: preVideoData);
        getRoomByRoomID(id);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    } finally {
      _subscription?.unsubscribe();
      _subscription = null;
      state = state.copywith(uploadingPreVideo: false);
    }
  }

  Future<void> pickPostVideo(String id) async {
    state = state.copywith(uploadingPostVideo: true);
    final bool isDataMissing = state.walls.any(
      (w) => (w["isCompleted"] ?? false) == false,
    );
    final Map<String, dynamic> missingWall = state.walls.firstWhere(
      (w) => (w["isCompleted"] ?? false) == false,
      orElse: () => <String, dynamic>{},
    );
    if (isDataMissing) {
      showCustomSnackBar(
        message:
            "Please upload ${missingWall["direction"] ?? "all"} wall details before proceeding.",
      );
      state = state.copywith(uploadingPostVideo: false);
      return;
    }
    try {
      _subscription = VideoCompress.compressProgress$.subscribe((progress) {
        state = state.copywith(postCompressionProgress: progress);
      });
      final videoPath = await picker.pickAndSaveVideo();
      if (videoPath != null) {
        final List<String> vPaths = videoPath.split(",");
        if (state.postVideoPath.isNotEmpty) {
          final File video = File(state.postVideoPath);
          if (await video.exists()) {
            await video.delete();
          }
        }
        if (state.postThumbnailPath.isNotEmpty) {
          final File thumbnail = File(state.postThumbnailPath);
          if (await thumbnail.exists()) {
            await thumbnail.delete();
          }
        }
        final Map<String, dynamic> postVideoData = {
          "postRoomVideo": {
            "videoPath": vPaths[0],
            "thumbnailPath": vPaths[1],
            "uploadedAt": "",
            "serverUrl": "",
          },
        };
        await _updateRoom(id: id, room: postVideoData);
        getRoomByRoomID(id);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    } finally {
      _subscription?.unsubscribe();
      _subscription = null;
      state = state.copywith(uploadingPostVideo: false);
    }
  }

  void getRoomByRoomID(String id) {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = repository.getLocalRoomByRoomId(id);
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        // CustomLogger.pP(apiData, message: "successData");
        _getWalls(apiData["wallIDs"] as List<String>);
        final String preVideoPath = apiData["preRoomVideo"]?["videoPath"] ?? "";
        final String preThumbnailPath =
            apiData["preRoomVideo"]?["thumbnailPath"] ?? "";
        final String postVideoPath =
            apiData["postRoomVideo"]?["videoPath"] ?? "";
        final String postThumbnailPath =
            apiData["postRoomVideo"]?["thumbnailPath"] ?? "";
        state = state.copywith(
          preVideoPath: preVideoPath,
          preThumbnailPath: preThumbnailPath,
          postVideoPath: postVideoPath,
          postThumbnailPath: postThumbnailPath,
          status: ApiStatus.success,
        );
      },
    );
  }

  void getRoomsByRoomIDs(List<String> ids) {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = repository.getLocalRoomsByRoomIDs(ids);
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

  void _getWalls(List<String> ids) {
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

  Future<void> _updateRoom({
    required String id,
    required Map<String, dynamic> room,
    String? successMessage,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    final storeResult = await repository.updateRoomLocally(id: id, room: room);
    storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to store room with ID : $id',
        );
        state = state.copywith(status: ApiStatus.error);
      },
      (_) {
        state = state.copywith(status: ApiStatus.success);
        showCustomSnackBar(
          message: successMessage ?? "Room updated successfully.",
        );
      },
    );
  }

  /// Method to uploading complete data to Server

  // Future<void> _uploadAndUpdateObjectFiles({
  //   required Map<String, dynamic> object,
  //   required Map<String, dynamic> postData,
  // }) async {
  //   final String objectID = object["mobileobstaclecode"];
  //   final String objectFilePath = object["obstacleimage"]?["imagePath"] ?? '';
  //   final String objectServerUrl = object["obstacleimage"]?["serverUrl"] ?? '';
  //   if (objectServerUrl.isEmpty && objectFilePath.isNotEmpty) {
  //     final imageResult = await repository.uploadImage(
  //       path: objectFilePath,
  //       postData: postData,
  //     );
  //     await imageResult.fold(
  //       (failure) {
  //         showCustomSnackBar(
  //           message: failure.message ?? 'Failed to upload object image',
  //         );
  //       },
  //       (apiData) async {
  //         final String uploadedAt = DateTime.now().toIso8601String();
  //         object["obstacleimage"]["uploadedAt"] = uploadedAt;
  //         object["obstacleimage"]["serverUrl"] =
  //             (apiData["data"] as List).first;
  //         await wallRepository.storeObjectLocally(id: objectID, object: object);
  //       },
  //     );
  //   } else {
  //     showCustomSnackBar(message: 'Please upload object image');
  //   }
  // }

  // Future<void> _uploadAndUpdateWallFiles({
  //   required Map<String, dynamic> wall,
  //   required Map<String, dynamic> schoolData,
  //   required String roomCode,
  // }) async {
  //   final Map<String, dynamic> wallPostData = {
  //     'SchoolCode': schoolData["schoolCode"],
  //     'PlanId': schoolData["planId"],
  //     'ProjectCode': schoolData["projectCode"],
  //     'UserId': userID,
  //     'RoomCode': roomCode,
  //     'ProjectId': schoolData["projectId"],
  //     'WallCode': wall["mobilewallcode"],
  //   };
  //   final String wallID = wall["mobilewallcode"];
  //   // Uploading DXF File and Updating server url
  //   final String dxfFilePath = wall["wallDXFFile"]?["filePath"] ?? '';
  //   final String dxfServerUrl = wall["wallDXFFile"]?["serverUrl"] ?? '';
  //   if (dxfServerUrl.isEmpty && dxfFilePath.isNotEmpty) {
  //     final wallDxfResult = await repository.uploadImage(
  //       path: dxfFilePath,
  //       postData: wallPostData,
  //     );
  //     await wallDxfResult.fold(
  //       (dxfFailure) {
  //         showCustomSnackBar(
  //           message: dxfFailure.message ?? 'Failed to upload DXF File',
  //         );
  //       },
  //       (wallDXFData) async {
  //         final String uploadedAt = DateTime.now().toIso8601String();
  //         wall["wallDXFFile"]["uploadedAt"] = uploadedAt;
  //         wall["wallDXFFile"]["serverUrl"] =
  //             (wallDXFData["data"] as List).first;
  //         await repository.storeWallLocally(id: wallID, wall: wall);
  //       },
  //     );
  //   } else {
  //     showCustomSnackBar(
  //       message: 'DXF File not created for ${wall["wallDirection"]} wall',
  //     );
  //   }
  //   // Uploading Measurement File and Updating server url
  //   final String measurementFilePath =
  //       wall["wallMeasurementphoto"]?["imagePath"] ?? '';
  //   final String measurementServerUrl =
  //       wall["wallMeasurementphoto"]?["serverUrl"] ?? '';
  //   if (measurementServerUrl.isEmpty && measurementFilePath.isNotEmpty) {
  //     final measurementResult = await repository.uploadImage(
  //       path: measurementFilePath,
  //       postData: wallPostData,
  //     );
  //     await measurementResult.fold(
  //       (measurementFailure) {
  //         showCustomSnackBar(
  //           message:
  //               measurementFailure.message ??
  //               'Failed to upload measurement image',
  //         );
  //       },
  //       (measurementData) async {
  //         final String uploadedAt = DateTime.now().toIso8601String();
  //         wall["wallMeasurementphoto"]["uploadedAt"] = uploadedAt;
  //         wall["wallMeasurementphoto"]["serverUrl"] =
  //             (measurementData["data"] as List).first;
  //         await repository.storeWallLocally(id: wallID, wall: wall);
  //       },
  //     );
  //   } else {
  //     showCustomSnackBar(
  //       message:
  //           'Measurement image not found for ${wall["wallDirection"]} wall',
  //     );
  //   }
  //   // Uploading Wall Images and Updating server url
  //   List<Map<String, dynamic>> wallImages = (wall["wallPhoto"] as List)
  //       .map<Map<String, dynamic>>((w) => Map<String, dynamic>.from(w))
  //       .toList();
  //   for (int i = 0; i < wallImages.length; i++) {
  //     final String imagePath = wallImages[i]["imagePath"] ?? '';
  //     final String imageServerUrl = wallImages[i]["serverUrl"] ?? '';
  //     if (imageServerUrl.isEmpty && imagePath.isNotEmpty) {
  //       final wallImageResult = await repository.uploadImage(
  //         path: imagePath,
  //         postData: wallPostData,
  //       );
  //       await wallImageResult.fold(
  //         (wallImageFailure) {
  //           showCustomSnackBar(
  //             message:
  //                 wallImageFailure.message ??
  //                 'Failed to upload measurement image',
  //           );
  //         },
  //         (wallImageData) async {
  //           final String uploadedAt = DateTime.now().toIso8601String();
  //           wallImages[i]["uploadedAt"] = uploadedAt;
  //           wallImages[i]["serverUrl"] = (wallImageData["data"] as List).first;
  //           wall["wallPhoto"] = wallImages;
  //           await repository.storeWallLocally(id: wallID, wall: wall);
  //         },
  //       );
  //     } else {
  //       showCustomSnackBar(message: 'Wall image not found at index ${i + 1}');
  //     }
  //   }
  //   // Uploading objects images
  //   final objectResult = wallRepository.getLocalObjectsByObjectIds(
  //     List<String>.from(wall["objectIDs"]),
  //   );
  //   await objectResult.fold(
  //     (wallFailure) {
  //       showCustomSnackBar(
  //         message: wallFailure.message ?? 'Failed to get wall objects',
  //       );
  //     },
  //     (objects) async {
  //       if (objects.any((w) => !w["isCompleted"])) {
  //         showCustomSnackBar(message: "All object details are not completed");
  //         return;
  //       }
  //       for (Map<String, dynamic> object in objects) {
  //         await _uploadAndUpdateObjectFiles(
  //           object: object,
  //           postData: wallPostData,
  //         );
  //       }
  //     },
  //   );
  // }

  // Future<void> _uploadAndUpdateRoomFiles({
  //   required String roomID,
  //   required Map<String, dynamic> schoolData,
  // }) async {
  //   final storeResult = repository.getLocalRoomByRoomId(roomID);
  //   await storeResult.fold(
  //     (failure) {
  //       showCustomSnackBar(
  //         message: failure.message ?? 'Failed to get room data',
  //       );
  //     },
  //     (room) async {
  //       if (room["roomvideo"] == null || room["roomvideo"].isEmpty) {
  //         showCustomSnackBar(message: 'Upload room video.');
  //         return;
  //       } else if (room["serverUrl"] == null || room["serverUrl"].isEmpty) {
  //         final Map<String, dynamic> postData = {
  //           'SchoolCode': schoolData["schoolCode"],
  //           'PlanId': schoolData["planId"],
  //           'ProjectCode': schoolData["projectCode"],
  //           'UserId': userID,
  //           'RoomCode': room["mobileroomcode"],
  //           'ProjectId': schoolData["projectId"],
  //         };
  //         final roomVidResult = await repository.uploadVideo(
  //           path: room["roomvideo"],
  //           postData: postData,
  //         );
  //         await roomVidResult.fold(
  //           (vidFailure) {
  //             showCustomSnackBar(
  //               message: vidFailure.message ?? 'Failed to upload video',
  //             );
  //           },
  //           (roomVidData) async {
  //             final String uploadedAt = DateTime.now().toIso8601String();
  //             room["uploadedAt"] = uploadedAt;
  //             room["serverUrl"] = (roomVidData["data"] as List).first;
  //             await repository.storeRoomLocally(
  //               id: room["mobileroomcode"],
  //               room: room,
  //             );
  //           },
  //         );
  //       }
  //       final wallResult = repository.getLocalWallsByWallIds(
  //         List<String>.from(room["wallIDs"]),
  //       );
  //       await wallResult.fold(
  //         (wallFailure) {
  //           showCustomSnackBar(
  //             message: wallFailure.message ?? 'Failed to get Walls',
  //           );
  //         },
  //         (walls) async {
  //           if (walls.any((w) => !w["isCompleted"])) {
  //             showCustomSnackBar(message: "All wall details are not completed");
  //             return;
  //           }
  //           for (Map<String, dynamic> wall in walls) {
  //             await _uploadAndUpdateWallFiles(
  //               wall: wall,
  //               schoolData: schoolData,
  //               roomCode: room["mobileroomcode"],
  //             );
  //           }
  //         },
  //       );
  //     },
  //   );
  // }

  // Future<void> _uploadRawData({
  //   required String roomID,
  //   required Map<String, dynamic> schoolData,
  // }) async {
  //   Map<String, dynamic> completeRoomData = {};
  //   bool hasError = false;
  //   final storeResult = repository.getLocalRoomByRoomId(roomID);
  //   await storeResult.fold(
  //     (failure) {
  //       showCustomSnackBar(
  //         message: failure.message ?? 'Failed to get room data',
  //       );
  //     },
  //     (data) async {
  //       final String roomServerUrl = data["serverUrl"] ?? "";
  //       if (roomServerUrl.isEmpty) {
  //         showCustomSnackBar(
  //           message: "Room video is not uploaded to server. Please try again.",
  //         );
  //         hasError = true;
  //         return;
  //       }
  //       final Map<String, dynamic> roomData = {
  //         "userId": userID,
  //         "projectid": schoolData["projectId"],
  //         "planid": schoolData["planId"],
  //         "schoolid": schoolData["schoolId"],
  //         "roomtype": data["roomtype"]["id"],
  //         "roomname": data["roomname"],
  //         "noofwalls": data["noofwalls"],
  //         "floor": data["floor"],
  //         "roomvideo": roomServerUrl,
  //         "mobileroomcode": data["mobileroomcode"],
  //       };
  //       completeRoomData.addAll(roomData);
  //       final storeWallsResult = repository.getLocalWallsByWallIds(
  //         List<String>.from(data["wallIDs"]),
  //       );
  //       storeWallsResult.fold(
  //         (failure) {
  //           showCustomSnackBar(
  //             message: failure.message ?? 'Failed to get walls data',
  //           );
  //         },
  //         (walls) {
  //           if (walls.any((w) => !w["isCompleted"])) {
  //             showCustomSnackBar(
  //               message:
  //                   "All wall details are not completed. Please try again.",
  //             );
  //             hasError = true;
  //             return;
  //           }
  //           List<Map<String, dynamic>> wallsData = [];
  //           for (Map<String, dynamic> wall in walls) {
  //             final List<String> wallConditionsIds =
  //                 (wall["wallConditions"] as List? ?? [])
  //                     .map<String>((wC) => wC["id"])
  //                     .toList();
  //             Map<String, dynamic> wallData = {
  //               "wallDirection": wall["wallDirection"],
  //               "wallCondition": wallConditionsIds.join(", "),
  //               "wallExecution": wall["wallExecution"] ?? true ? 1 : 2,
  //               "wallDXFFile": wall["wallDXFFile"]["serverUrl"],
  //               "wallMeasurementphoto":
  //                   wall["wallMeasurementphoto"]["serverUrl"],
  //               "wallVideo": null,
  //               "wallPhoto": (wall["wallPhoto"] as List)
  //                   .map((img) => img["serverUrl"])
  //                   .toList(),
  //               "wallHeight": wall["wallHeight"],
  //               "wallWidth": wall["wallWidth"],
  //               "wallAreaSqft": wall["wallAreaSqft"],
  //               "mobilewallcode": wall["mobilewallcode"],
  //             };
  //             final storeObjectResult = wallRepository
  //                 .getLocalObjectsByObjectIds(
  //                   List<String>.from(wall["objectIDs"]),
  //                 );
  //             storeObjectResult.fold(
  //               (failure) {
  //                 showCustomSnackBar(
  //                   message: failure.message ?? 'Failed to get objects data',
  //                 );
  //               },
  //               (objects) {
  //                 if (objects.any((o) => !o["isCompleted"])) {
  //                   showCustomSnackBar(
  //                     message:
  //                         "All object details are not completed. Please try again.",
  //                   );
  //                   hasError = true;
  //                   return;
  //                 }
  //                 List<Map<String, dynamic>> objectsData = [];
  //                 for (Map<String, dynamic> object in objects) {
  //                   final String objectName =
  //                       object["objectName"] == null ||
  //                           object["objectName"].isEmpty
  //                       ? object["objectType"]["name"]
  //                       : "${object["objectType"]["name"]} - ${object["objectName"]}";
  //                   Map<String, dynamic> objectData = {
  //                     "objectName": objectName,
  //                     "height": object["height"],
  //                     "Width": object["Width"],
  //                     "areaSqft": object["areaSqft"],
  //                     "obstacleimage": object["obstacleimage"]["serverUrl"],
  //                     "obstaclevideo": null,
  //                     "top": object["top"],
  //                     "bottom": object["bottom"],
  //                     "left": object["left"],
  //                     "right": object["right"],
  //                     "mobileobstaclecode": object["mobileobstaclecode"],
  //                   };
  //                   objectsData.add(objectData);
  //                 }
  //                 wallData["mobileWallObstacles"] = objectsData;
  //               },
  //             );
  //             wallsData.add(wallData);
  //           }
  //           completeRoomData["mobileRoomWalls"] = wallsData;
  //         },
  //       );
  //       if (!hasError) {
  //         // CustomLogger.pP(completeRoomData);
  //         final result = await repository.uploadRoomData(
  //           roomData: completeRoomData,
  //         );
  //         await result.fold(
  //           (failure) {
  //             showCustomSnackBar(
  //               message: failure.message ?? 'Failed to upload object image',
  //             );
  //           },
  //           (apiData) async {
  //             final String syncedAt = DateTime.now().toIso8601String();
  //             data["syncedAt"] = syncedAt;
  //             data["isSynced"] = true;
  //             await repository.storeRoomLocally(
  //               id: data["mobileroomcode"],
  //               room: data,
  //             );
  //             getRoomsBySchoolID(data["schoolID"]);
  //             showCustomSnackBar(
  //               message:
  //                   apiData["message"] ?? 'Room data uploaded successfully.',
  //             );
  //           },
  //         );
  //       }
  //     },
  //   );
  // }

  // Future<void> postCompleteData({
  //   required Map<String, dynamic> room,
  //   required Map<String, dynamic> schoolData,
  // }) async {
  //   state = state.copywith(uploadingRoom: true, roomName: room["roomname"]);
  //   final String roomID = room["mobileroomcode"];
  //   final isConnected = await NetworkChecker.hasInternetConnection();
  //   if (isConnected) {
  //     state = state.copywith(uploadingFiles: true);
  //     await _uploadAndUpdateRoomFiles(roomID: roomID, schoolData: schoolData);
  //     state = state.copywith(uploadingFiles: false);
  //     await _uploadRawData(roomID: roomID, schoolData: schoolData);
  //   } else {
  //     showCustomSnackBar(message: 'No internet. Please check your connection.');
  //   }
  //   state = state.copywith(uploadingRoom: false, roomName: "");
  // }
}

final executionRoomProvider =
    StateNotifierProvider<ExecutionRoomStateNotifier, ExecutionRoomState>(
      (ref) => sl<ExecutionRoomStateNotifier>(),
    );
