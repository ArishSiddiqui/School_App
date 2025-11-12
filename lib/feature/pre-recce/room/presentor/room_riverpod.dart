import 'dart:async';
import 'dart:io';

import 'package:can_image/core/error/exceptions.dart';
import 'package:can_image/core/extensions/custom_extensions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:v_video_compressor/v_video_compressor.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/image_video_picker/image_video_picker.dart';
import '../../../../core/logManager/log_manager.dart';
import '../../../../core/networkChecker/network_checker.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import '../../project/presentor/project_repository.dart';
import '../../wall/presentor/wall_repository.dart';
import 'room_repository.dart';
import 'room_state.dart';

class RoomStateNotifier extends StateNotifier<RoomState> {
  final RoomRepository repository;
  final WallRepository wallRepository;
  final ProjectRepository projectRepository;
  final ImageVideoPicker picker;
  RoomStateNotifier({
    required this.repository,
    required this.wallRepository,
    required this.projectRepository,
    required this.picker,
  }) : super(const RoomState());

  StreamSubscription<VVideoProgressEvent>? _subscription;

  void goToRoomDetailPage({
    required Map<String, dynamic> roomData,
    required String folderAppendedPath,
  }) async {
    Head.to(
      AppPages.preRecceRoomDetail,
      arguments: PreRecceRoomDetailPageData(
        roomData: roomData,
        folderAppendedPath: folderAppendedPath,
      ),
    );
  }

  void goToWallPage({
    required Map<String, dynamic> roomData,
    required Map<String, dynamic> wallData,
    required String folderAppendedPath,
  }) async {
    if (roomData["roomvideo"] == null || roomData["roomvideo"].isEmpty) {
      showCustomSnackBar(
        message: "Please upload the room video before proceeding.",
      );
      return;
    }
    await Head.to(
      AppPages.preRecceWall,
      arguments: PreRecceWallPageData(
        roomData: roomData,
        wallData: wallData,
        folderAppendedPath: folderAppendedPath,
      ),
    );
    getWalls(roomData);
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
    await getRoomsBySchoolID(room["schoolID"]);
  }

  void viewVideo({required String path}) {
    Head.to(AppPages.videoPlayer, arguments: VideoImageViewerData(path: path));
  }

  Future<void> pickVideo({
    required Map<String, dynamic> roomData,
    required String folderAppendedPath,
  }) async {
    state = state.copywith(uploadingVideo: true);
    try {
      _subscription = VVideoCompressor.progressStream.listen((progress) {
        state = state.copywith(compressionProgress: progress.progress);
      });
      final videoPath = await picker.pickAndSaveVideo(
        appendedPath: folderAppendedPath,
      );
      if (videoPath != null) {
        LogManager.traceEvent(
          gesture,
          "User picked a room video — saved locally for later upload to the server.",
        );
        final List<String> vPaths = videoPath.split(",");
        final String id = roomData["mobileroomcode"];
        if (state.videoPath.isNotEmpty) {
          final File video = File(state.videoPath);
          if (await video.exists()) {
            await video.delete();
          }
        }
        if (state.thumbnailPath.isNotEmpty) {
          final File thumbnail = File(state.thumbnailPath);
          if (await thumbnail.exists()) {
            await thumbnail.delete();
          }
        }
        roomData["roomvideo"] = vPaths[0];
        roomData["roomvideoThumbnail"] = vPaths[1];
        final Map<String, dynamic> room = roomData;
        await storeRoom(id: id, room: room, addingVideo: true);
        state = state.copywith(videoPath: vPaths[0], thumbnailPath: vPaths[1]);
        await getRoomsBySchoolID(room["schoolID"]);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    } finally {
      _subscription?.cancel();
      state = state.copywith(uploadingVideo: false);
    }
  }

  Future<void> getRoomsBySchoolID(
    int schoolID, {
    Map<String, dynamic>? school,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = repository.getLocalRoomsBySchoolId(schoolID);
    await localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) async {
        state = state.copywith(rooms: apiData, status: ApiStatus.success);
        if (school != null) {
          double totalRoomArea = apiData.fold(
            0.0,
            (sum, room) => sum + (room["totalWallArea"] ?? 0.0),
          );
          school["calculatedSqft"] = totalRoomArea;
          final storeResult = await projectRepository.storePlanLocally(
            id: school["planId"].toString(),
            plan: school,
          );
          storeResult.fold((failure) {
            showCustomSnackBar(
              message:
                  failure.message ??
                  'Failed to update project with ID : ${school["planId"]}',
            );
          }, (_) {});
        }
      },
    );
  }

  Future<void> deleteRoom(String id) async {
    state = state.copywith(status: ApiStatus.loading);
    LogManager.traceEvent(
      gesture,
      "User initiated delete action on existing class: $id.",
    );
    final localResult = await repository.deleteLocalRoom(id);
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (_) {
        state = state.copywith(status: ApiStatus.success);
        showCustomSnackBar(message: "Room deleted successfully.");
      },
    );
  }

  Future<void> deleteWall({
    required String id,
    required Map<String, dynamic> roomData,
  }) async {
    if (state.walls.length <= 1) {
      showCustomSnackBar(
        message: "You can’t delete all walls, at least one wall must remain.",
      );
      return;
    }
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
        await getRoomsBySchoolID(roomData["schoolID"]);
        getWalls(roomData);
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
    for (int x = addedWallNos; x < wallNo; x++) {
      final String wallID = "WL_${DateTime.now().toUniqueID()}";
      final Map<String, dynamic> wall = {
        "roomID": roomID,
        "wallDirection": x >= 4 ? "Wall ${x - 3}" : wallNames[x],
        "wallCondition": "",
        "wallConditions": [],
        "wallExecution": true,
        "wallDXFFile": {"filePath": "", "uploadedAt": "", "serverUrl": ""},
        "wallMeasurementphoto": {
          "imagePath": "",
          "uploadedAt": "",
          "serverUrl": "",
          "isAIImage": true,
        },
        "wallDimesionPhoto": {
          "imagePath": "",
          "uploadedAt": "",
          "serverUrl": "",
        },
        "wallPhoto": [],
        "wallHeight": null,
        "wallWidth": null,
        "wallAreaSqft": null,
        "mobilewallcode": wallID,
        "objectIDs": [],
        "createdAt": DateTime.now().toIso8601String(),
        "completedAt": null,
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

  Future<void> updateWallName({
    required String id,
    required Map<String, dynamic> wall,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = await wallRepository.updateLocalWallById(
      id: id,
      wall: wall,
    );
    await localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) async {
        state = state.copywith(status: ApiStatus.success);
        showCustomSnackBar(
          message: 'Wall name have been successfully updated.',
        );
      },
    );
  }

  void getWalls(Map<String, dynamic> room) async {
    final List<String> ids = room["wallIDs"] as List<String>;
    final storeResult = repository.getLocalWallsByWallIds(ids);
    await storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to get walls data',
        );
      },
      (data) async {
        state = state.copywith(walls: data);
        double totalWallArea = data.fold(
          0.0,
          (sum, wall) => sum + (wall["wallAreaSqft"] ?? 0.0),
        );
        final String id = room["mobileroomcode"];
        room["totalWallArea"] = totalWallArea;
        final storeResult = await repository.storeRoomLocally(
          id: id,
          room: room,
        );
        storeResult.fold((failure) {
          showCustomSnackBar(
            message: failure.message ?? 'Failed to store room with ID : $id',
          );
          state = state.copywith(status: ApiStatus.error);
        }, (_) {});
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
    LogManager.traceEvent(
      gesture,
      isUpdating
          ? "User initiated 'Update Existing Class' action for Class ID: $id."
          : "User initiated 'Add New Class' action.",
    );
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
      showCustomSnackBar(message: 'Please upload object image');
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
    // Uploading Measurement File with dimension and Updating server url
    final String measurementWDFilePath =
        wall["wallDimesionPhoto"]?["imagePath"] ?? '';
    final String measurementWDServerUrl =
        wall["wallDimesionPhoto"]?["serverUrl"] ?? '';
    if (measurementWDServerUrl.isEmpty && measurementWDFilePath.isNotEmpty) {
      final measurementResult = await repository.uploadImage(
        path: measurementWDFilePath,
        postData: wallPostData,
      );
      await measurementResult.fold(
        (measurementWDFailure) {
          showCustomSnackBar(
            message:
                measurementWDFailure.message ??
                'Failed to upload measurement image',
          );
        },
        (measurementWDData) async {
          final String uploadedAt = DateTime.now().toIso8601String();
          wall["wallDimesionPhoto"]["uploadedAt"] = uploadedAt;
          wall["wallDimesionPhoto"]["serverUrl"] =
              (measurementWDData["data"] as List).first;
          await repository.storeWallLocally(id: wallID, wall: wall);
        },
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

  Future<void> _uploadRawData({
    required String roomID,
    required Map<String, dynamic> schoolData,
  }) async {
    final Position? position = await getCurrentLocation();
    if (position == null) {
      return;
    }
    Map<String, dynamic> completeRoomData = {};
    bool hasError = false;
    final storeResult = repository.getLocalRoomByRoomId(roomID);
    await storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to get room data',
        );
      },
      (data) async {
        final String roomServerUrl = data["serverUrl"] ?? "";
        if (roomServerUrl.isEmpty) {
          showCustomSnackBar(
            message: "Room video is not uploaded to server. Please try again.",
          );
          hasError = true;
          return;
        }
        final Map<String, dynamic> roomData = {
          "userId": userID,
          "projectid": schoolData["projectId"],
          "planid": schoolData["planId"],
          "schoolid": schoolData["schoolId"],
          "roomtype": data["roomtype"]["id"],
          "roomname": data["roomname"],
          "noofwalls": data["noofwalls"],
          "floor": data["floor"],
          "roomvideo": roomServerUrl,
          "mobileroomcode": data["mobileroomcode"],
          "latitude": position.latitude,
          "longitude": position.longitude,
          "isRework": data["isRework"] ?? false,
          "createdDateInMobile": data["createdAt"],
        };
        completeRoomData.addAll(roomData);
        final storeWallsResult = repository.getLocalWallsByWallIds(
          List<String>.from(data["wallIDs"]),
        );
        storeWallsResult.fold(
          (failure) {
            showCustomSnackBar(
              message: failure.message ?? 'Failed to get walls data',
            );
          },
          (walls) {
            if (walls.any((w) => !w["isCompleted"])) {
              showCustomSnackBar(
                message:
                    "All wall details are not completed. Please try again.",
              );
              hasError = true;
              return;
            }
            List<Map<String, dynamic>> wallsData = [];
            for (Map<String, dynamic> wall in walls) {
              final List<String> wallConditionsIds =
                  (wall["wallConditions"] as List? ?? [])
                      .map<String>((wC) => wC["id"])
                      .toList();
              Map<String, dynamic> wallData = {
                "wallId": wall["wallID"],
                "wallDirection": wall["wallDirection"],
                "wallCondition": wallConditionsIds.join(", "),
                "wallExecution": wall["wallExecution"] ?? true ? 1 : 2,
                "wallDXFFile": wall["wallDXFFile"]["serverUrl"],
                "wallMeasurementphoto":
                    wall["wallMeasurementphoto"]["serverUrl"],
                "wallDimensionImage": wall["wallDimesionPhoto"]["serverUrl"],
                "wallVideo": null,
                "wallPhoto": (wall["wallPhoto"] as List)
                    .map((img) => img["serverUrl"])
                    .toList(),
                "wallHeight": wall["wallHeight"],
                "wallWidth": wall["wallWidth"],
                "wallAreaSqft": wall["wallAreaSqft"],
                "lengthOfWire": double.parse(wall["wireLength"] ?? "0.0"),
                "mobilewallcode": wall["mobilewallcode"],
                "starDateFromMobile": wall["createdAt"],
                "endDateFromMobile": wall["completedAt"],
              };
              final storeObjectResult = wallRepository
                  .getLocalObjectsByObjectIds(
                    List<String>.from(wall["objectIDs"]),
                  );
              storeObjectResult.fold(
                (failure) {
                  showCustomSnackBar(
                    message: failure.message ?? 'Failed to get objects data',
                  );
                },
                (objects) {
                  if (objects.any((o) => !o["isCompleted"])) {
                    showCustomSnackBar(
                      message:
                          "All object details are not completed. Please try again.",
                    );
                    hasError = true;
                    return;
                  }
                  List<Map<String, dynamic>> objectsData = [];
                  for (Map<String, dynamic> object in objects) {
                    final String objectName =
                        object["objectName"] == null ||
                            object["objectName"].isEmpty
                        ? object["objectType"]["name"]
                        : "${object["objectType"]["name"]} - ${object["objectName"]}";
                    Map<String, dynamic> objectData = {
                      "objectName": objectName,
                      "height": object["height"],
                      "Width": object["Width"],
                      "areaSqft": object["areaSqft"],
                      "obstacleimage": object["obstacleimage"]["serverUrl"],
                      "obstaclevideo": null,
                      "top": object["top"],
                      "bottom": object["bottom"],
                      "left": object["left"],
                      "right": object["right"],
                      "mobileobstaclecode": object["mobileobstaclecode"],
                      "isBillableObstacle": object["billable"],
                    };
                    objectsData.add(objectData);
                  }
                  wallData["mobileWallObstacles"] = objectsData;
                },
              );
              wallsData.add(wallData);
            }
            completeRoomData["mobileRoomWalls"] = wallsData;
          },
        );
        if (!hasError) {
          // CustomLogger.pP(completeRoomData);
          LogManager.traceEvent(
            gesture,
            "Sharing complete room data to server for Room ID: $roomID",
          );
          final result = await repository.uploadRoomData(
            roomData: completeRoomData,
          );
          await result.fold(
            (failure) {
              showCustomSnackBar(
                message: failure.message ?? 'Failed to upload object image',
              );
            },
            (apiData) async {
              final String syncedAt = DateTime.now().toIso8601String();
              data["syncedAt"] = syncedAt;
              data["isSynced"] = true;
              await repository.storeRoomLocally(
                id: data["mobileroomcode"],
                room: data,
              );
              await getRoomsBySchoolID(data["schoolID"]);
              showCustomSnackBar(
                message:
                    apiData["message"] ?? 'Room data uploaded successfully.',
              );
            },
          );
        }
      },
    );
  }

  Future<void> postCompleteData({
    required Map<String, dynamic> room,
    required Map<String, dynamic> schoolData,
  }) async {
    state = state.copywith(uploadingRoom: true, roomName: room["roomname"]);
    final String roomID = room["mobileroomcode"];
    final isConnected = await NetworkChecker.hasInternetConnection();
    if (isConnected) {
      state = state.copywith(uploadingFiles: true);
      await _uploadAndUpdateRoomFiles(roomID: roomID, schoolData: schoolData);
      state = state.copywith(uploadingFiles: false);
      await _uploadRawData(roomID: roomID, schoolData: schoolData);
    } else {
      showCustomSnackBar(message: 'No internet. Please check your connection.');
    }
    state = state.copywith(uploadingRoom: false, roomName: "");
  }

  Future<void> shareCompleteData({
    required Map<String, dynamic> room,
    required Map<String, dynamic> schoolData,
    required String appendedPath,
  }) async {
    state = state.copywith(uploadingRoom: true, roomName: room["roomname"]);
    final String roomID = room["mobileroomcode"];
    final bool failed = await _createRawData(
      roomID: roomID,
      schoolData: schoolData,
      appendedPath: "$appendedPath/$roomID",
    );
    if (!failed) {
      String? zipFilePath;
      try {
        zipFilePath = await zipFolder("$appendedPath/$roomID");
      } on LocalDBException catch (e) {
        showCustomSnackBar(message: e.message ?? "Failed to create ZIP file.");
      } catch (_) {
        showCustomSnackBar(
          message: "Failed to create ZIP file. Please try again.",
        );
      }
      final isConnected = await NetworkChecker.hasInternetConnection();
      if (isConnected) {
        if (zipFilePath != null) {
          LogManager.traceEvent(
            gesture,
            "User attempted to share complete room data for ID $roomID in ZIP format",
          );
          await ShareUtil.shareFile(zipFilePath);
        } else {
          showCustomSnackBar(message: "Zip file missing. Kindly try again.");
        }
      } else {
        showCustomSnackBar(
          message: 'No internet. Please check your connection.',
        );
      }
    }
    state = state.copywith(uploadingRoom: false, roomName: "");
  }

  Future<bool> _createRawData({
    required String roomID,
    required String appendedPath,
    required Map<String, dynamic> schoolData,
  }) async {
    Map<String, dynamic> completeRoomData = {};
    bool hasError = false;
    final storeResult = repository.getLocalRoomByRoomId(roomID);
    await storeResult.fold(
      (failure) {
        showCustomSnackBar(
          message: failure.message ?? 'Failed to get room data',
        );
        hasError = true;
        return;
      },
      (data) async {
        final String roomVideoUrl = data["roomvideo"] ?? "";
        if (roomVideoUrl.isEmpty) {
          showCustomSnackBar(
            message:
                "Room video not detected. Please record the video to proceed.",
          );
          hasError = true;
          return;
        }
        final Map<String, dynamic> roomData = {
          "userId": userID,
          "projectid": schoolData["projectId"],
          "planid": schoolData["planId"],
          "schoolid": schoolData["schoolId"],
          "roomtype": data["roomtype"]["id"],
          "roomname": data["roomname"],
          "noofwalls": data["noofwalls"],
          "floor": data["floor"],
          "roomvideo": roomVideoUrl,
          "mobileroomcode": data["mobileroomcode"],
          "isRework": data["isRework"] ?? false,
          "createdDateInMobile": data["createdAt"],
        };
        completeRoomData.addAll(roomData);
        final storeWallsResult = repository.getLocalWallsByWallIds(
          List<String>.from(data["wallIDs"]),
        );
        storeWallsResult.fold(
          (failure) {
            showCustomSnackBar(
              message: failure.message ?? 'Failed to get walls data',
            );
            hasError = true;
            return;
          },
          (walls) {
            if (walls.any((w) => !w["isCompleted"])) {
              showCustomSnackBar(
                message:
                    "All wall details are not completed. Please try again.",
              );
              hasError = true;
              return;
            }
            List<Map<String, dynamic>> wallsData = [];
            for (Map<String, dynamic> wall in walls) {
              final List<String> wallConditionsIds =
                  (wall["wallConditions"] as List? ?? [])
                      .map<String>((wC) => wC["id"])
                      .toList();
              Map<String, dynamic> wallData = {
                "wallId": wall["wallID"],
                "wallDirection": wall["wallDirection"],
                "wallCondition": wallConditionsIds.join(", "),
                "wallExecution": wall["wallExecution"] ?? true ? 1 : 2,
                "wallDXFFile": wall["wallDXFFile"]["filePath"],
                "wallMeasurementphoto":
                    wall["wallMeasurementphoto"]["imagePath"],
                "wallDimesionPhoto": wall["wallDimesionPhoto"]["imagePath"],
                "wallVideo": null,
                "wallPhoto": (wall["wallPhoto"] as List)
                    .map((img) => img["imagePath"])
                    .toList(),
                "wallHeight": wall["wallHeight"],
                "wallWidth": wall["wallWidth"],
                "wallAreaSqft": wall["wallAreaSqft"],
                "lengthOfWire": double.parse(wall["wireLength"] ?? "0.0"),
                "mobilewallcode": wall["mobilewallcode"],
                "starDateFromMobile": wall["createdAt"],
                "endDateFromMobile": wall["completedAt"],
              };
              final storeObjectResult = wallRepository
                  .getLocalObjectsByObjectIds(
                    List<String>.from(wall["objectIDs"]),
                  );
              storeObjectResult.fold(
                (failure) {
                  showCustomSnackBar(
                    message: failure.message ?? 'Failed to get objects data',
                  );
                  hasError = true;
                  return;
                },
                (objects) {
                  if (objects.any((o) => !o["isCompleted"])) {
                    showCustomSnackBar(
                      message:
                          "All object details are not completed. Please try again.",
                    );
                    hasError = true;
                    return;
                  }
                  List<Map<String, dynamic>> objectsData = [];
                  for (Map<String, dynamic> object in objects) {
                    final String objectName =
                        object["objectName"] == null ||
                            object["objectName"].isEmpty
                        ? object["objectType"]["name"]
                        : "${object["objectType"]["name"]} - ${object["objectName"]}";
                    Map<String, dynamic> objectData = {
                      "objectName": objectName,
                      "height": object["height"],
                      "Width": object["Width"],
                      "areaSqft": object["areaSqft"],
                      "obstacleimage": object["obstacleimage"]["imagePath"],
                      "obstaclevideo": null,
                      "top": object["top"],
                      "bottom": object["bottom"],
                      "left": object["left"],
                      "right": object["right"],
                      "mobileobstaclecode": object["mobileobstaclecode"],
                    };
                    objectsData.add(objectData);
                  }
                  wallData["mobileWallObstacles"] = objectsData;
                },
              );
              wallsData.add(wallData);
            }
            completeRoomData["mobileRoomWalls"] = wallsData;
          },
        );
        if (!hasError) {
          // CustomLogger.pP(completeRoomData);
          await picker.saveJsonFile(
            data: completeRoomData,
            appendedPath: appendedPath,
          );
        }
      },
    );
    return hasError;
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
