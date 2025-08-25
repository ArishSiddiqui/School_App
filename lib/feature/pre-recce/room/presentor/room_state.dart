import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class RoomState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> rooms;
  final bool uploadingVideo;
  final double? compressionProgress;
  final String thumbnailPath;
  final String videoPath;
  const RoomState({
    this.status = ApiStatus.initial,
    this.rooms = const <Map<String, dynamic>>[],
    this.uploadingVideo = false,
    this.compressionProgress,
    this.thumbnailPath = "",
    this.videoPath = "",
  });

  RoomState copywith({
    List<Map<String, dynamic>>? rooms,
    ApiStatus? status,
    bool? uploadingVideo,
    double? compressionProgress,
    String? thumbnailPath,
    String? videoPath,
  }) {
    return RoomState(
      status: status ?? this.status,
      rooms: rooms ?? this.rooms,
      uploadingVideo: uploadingVideo ?? this.uploadingVideo,
      compressionProgress: compressionProgress,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      videoPath: videoPath ?? this.videoPath,
    );
  }

  @override
  List<Object?> get props => [
    status,
    rooms,
    uploadingVideo,
    compressionProgress,
    thumbnailPath,
    videoPath,
  ];
}
