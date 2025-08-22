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

  Future<void> pickVideo(Map<String, dynamic> roomData) async {
    state = state.copywith(uploadingVideo: true);
    try {
      VideoCompress.compressProgress$.subscribe((progress) {
        state = state.copywith(compressionProgress: progress);
        // debugPrint('Compression Progress: $progress%');
      });
      final videoPath = await picker.pickAndSaveVideo();
      if (videoPath != null) {
        final List<String> vPaths = videoPath.split(",");
        final String id = roomData["mobileroomcode"];
        roomData["roomvideo"] = vPaths[0];
        roomData["roomvideoThumbnail"] = vPaths[1];
        final Map<String, dynamic> room = roomData;
        await storeRoom(id: id, room: room);
        getRoomsBySchoolID(room["schoolID"]);
      }
    } catch (e) {
      showCustomSnackBar(message: e.toString());
    } finally {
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

  Future<void> storeRoom({
    required String id,
    required Map<String, dynamic> room,
    bool isUpdating = false,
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
        Head.back();
        showCustomSnackBar(
          message:
              "Room has been ${isUpdating ? "updated" : "added"} successfully.",
        );
      },
    );
  }
}

final roomProvider = StateNotifierProvider<RoomStateNotifier, RoomState>(
  (ref) => sl<RoomStateNotifier>(),
);
