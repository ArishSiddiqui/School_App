import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class OtherRoomState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> rooms;
  final List<Map<String, dynamic>> walls;
  final bool uploadingPreVideo;
  final double? preCompressionProgress;
  final String preThumbnailPath;
  final String preVideoPath;
  final bool uploadingRoom;
  final bool uploadingFiles;
  final String roomName;
  const OtherRoomState({
    this.status = ApiStatus.initial,
    this.rooms = const <Map<String, dynamic>>[],
    this.walls = const <Map<String, dynamic>>[],
    this.uploadingPreVideo = false,
    this.preCompressionProgress,
    this.preThumbnailPath = "",
    this.preVideoPath = "",
    this.uploadingRoom = false,
    this.uploadingFiles = false,
    this.roomName = "",
  });

  OtherRoomState copywith({
    List<Map<String, dynamic>>? rooms,
    List<Map<String, dynamic>>? walls,
    ApiStatus? status,
    bool? uploadingPreVideo,
    double? preCompressionProgress,
    String? preThumbnailPath,
    String? preVideoPath,
    bool? uploadingRoom,
    bool? uploadingFiles,
    String? roomName,
  }) {
    return OtherRoomState(
      status: status ?? this.status,
      rooms: rooms ?? this.rooms,
      walls: walls ?? this.walls,
      uploadingPreVideo: uploadingPreVideo ?? this.uploadingPreVideo,
      preCompressionProgress: preCompressionProgress,
      preThumbnailPath: preThumbnailPath ?? this.preThumbnailPath,
      preVideoPath: preVideoPath ?? this.preVideoPath,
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
    uploadingPreVideo,
    preCompressionProgress,
    preThumbnailPath,
    preVideoPath,
    uploadingRoom,
    uploadingFiles,
    roomName,
  ];
}
