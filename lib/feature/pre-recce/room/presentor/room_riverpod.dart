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
import 'room_repository.dart';
import 'room_state.dart';

class RoomStateNotifier extends StateNotifier<RoomState> {
  final RoomRepository repository;
  final ImageVideoPicker picker;
  RoomStateNotifier({required this.repository, required this.picker})
    : super(const RoomState());

  Subscription? _subscription;

  void goToRoomDetailPage({required Map<String, dynamic> roomData}) async {
    Head.to(AppPages.preRecceRoomDetail, arguments: roomData);
  }

  void goToWallPage({
    required Map<String, dynamic> roomData,
    required String wallName,
    Map<String, dynamic>? wallData,
  }) async {
    Head.to(
      AppPages.preRecceWall,
      arguments: PreRecceWallPageData(
        roomData: roomData,
        wallName: wallName,
        wallData: wallData,
      ),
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

  Future<void> createWalls({
    required String roomID,
    required int wallNo,
  }) async {
    final List<String> wallNames = ["Front", "Back", "Right", "Left"];
    for (int x = 0; x < wallNo; x++) {
      final String wallID = "WL_${DateTime.now().toUniqueID()}";
      final Map<String, dynamic> wall = {
        "roomID": roomID,
        "wallDirection": wallNames[x],
        "wallCondition": "",
        "wallExecution": true,
        "wallDXFFile": {"filePath": "", "uploadedAt": "", "serverUrl": ""},
        "wallMeasurementphoto": {
          "imagePath": "",
          "uploadedAt": "",
          "serverUrl": "",
        },
        "wallPhoto": [
          {"imagePath": "", "uploadedAt": "", "serverUrl": ""},
        ],
        "wallHeight": null,
        "wallWidth": null,
        "wallAreaSqft": null,
        "mobilewallcode": wallID,
        "objectIDs": [],
        "isCompleted": false,
      };
    }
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

  @override
  void dispose() {
    print("Disposing Room State");
    super.dispose();
  }
}

final roomProvider = StateNotifierProvider<RoomStateNotifier, RoomState>(
  (ref) => sl<RoomStateNotifier>(),
);
