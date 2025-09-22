import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class ExecutionWallState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> panels;
  final List<Map<String, dynamic>> wallImages;
  final bool uploadingVideo;
  final double? compressionProgress;
  final String thumbnailPath;
  final String videoPath;
  final List<Map<String, dynamic>> selectedConditions;
  final List<Map<String, dynamic>> panelImages;
  const ExecutionWallState({
    this.status = ApiStatus.initial,
    this.panels = const <Map<String, dynamic>>[],
    this.wallImages = const <Map<String, dynamic>>[],
    this.uploadingVideo = false,
    this.compressionProgress,
    this.thumbnailPath = "",
    this.videoPath = "",
    this.selectedConditions = const <Map<String, dynamic>>[],
    this.panelImages = const <Map<String, dynamic>>[],
  });

  ExecutionWallState copywith({
    List<Map<String, dynamic>>? panels,
    List<Map<String, dynamic>>? wallImages,
    ApiStatus? status,
    bool? uploadingVideo,
    double? compressionProgress,
    String? thumbnailPath,
    String? videoPath,
    List<Map<String, dynamic>>? selectedConditions,
    List<Map<String, dynamic>>? panelImages,
  }) {
    return ExecutionWallState(
      status: status ?? this.status,
      panels: panels ?? this.panels,
      wallImages: wallImages ?? this.wallImages,
      compressionProgress: compressionProgress,
      uploadingVideo: uploadingVideo ?? this.uploadingVideo,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      videoPath: videoPath ?? this.videoPath,
      selectedConditions: selectedConditions ?? this.selectedConditions,
      panelImages: panelImages ?? this.panelImages,
    );
  }

  @override
  List<Object?> get props => [
    status,
    panels,
    wallImages,
    compressionProgress,
    uploadingVideo,
    thumbnailPath,
    videoPath,
    selectedConditions,
    panelImages,
  ];
}
