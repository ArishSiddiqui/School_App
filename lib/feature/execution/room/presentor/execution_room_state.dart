import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class ExecutionRoomState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> rooms;
  final List<Map<String, dynamic>> walls;
  final bool uploadingVideo;
  final double? compressionProgress;
  final String thumbnailPath;
  final String videoPath;
  final bool uploadingRoom;
  final bool uploadingFiles;
  final String roomName;
  const ExecutionRoomState({
    this.status = ApiStatus.initial,
    this.rooms = const <Map<String, dynamic>>[],
    this.walls = const <Map<String, dynamic>>[],
    this.uploadingVideo = false,
    this.compressionProgress,
    this.thumbnailPath = "",
    this.videoPath = "",
    this.uploadingRoom = false,
    this.uploadingFiles = false,
    this.roomName = "",
  });

  ExecutionRoomState copywith({
    List<Map<String, dynamic>>? rooms,
    List<Map<String, dynamic>>? walls,
    ApiStatus? status,
    bool? uploadingVideo,
    double? compressionProgress,
    String? thumbnailPath,
    String? videoPath,
    bool? uploadingRoom,
    bool? uploadingFiles,
    String? roomName,
  }) {
    return ExecutionRoomState(
      status: status ?? this.status,
      rooms: rooms ?? this.rooms,
      walls: walls ?? this.walls,
      uploadingVideo: uploadingVideo ?? this.uploadingVideo,
      compressionProgress: compressionProgress,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      videoPath: videoPath ?? this.videoPath,
      uploadingRoom: uploadingRoom ?? this.uploadingRoom,
      uploadingFiles: uploadingFiles ?? this.uploadingFiles,
      roomName: roomName ?? this.roomName,
    );
  }

  @override
  List<Object?> get props => [
    status,
    rooms,
    walls,
    uploadingVideo,
    compressionProgress,
    thumbnailPath,
    videoPath,
    uploadingRoom,
    uploadingFiles,
    roomName,
  ];
}
