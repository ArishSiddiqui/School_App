import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class WallState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> objects;
  final List<Map<String, dynamic>> wallImages;
  final bool isExecutable;
  final bool isAIImage;
  final double? height;
  final double? width;
  final double? area;
  final String measurementImagePath;
  final bool savingDataLocally;
  const WallState({
    this.status = ApiStatus.initial,
    this.objects = const <Map<String, dynamic>>[],
    this.wallImages = const <Map<String, dynamic>>[],
    this.isExecutable = true,
    this.isAIImage = true,
    this.height,
    this.width,
    this.area,
    this.measurementImagePath = "",
    this.savingDataLocally = false,
  });

  WallState copywith({
    List<Map<String, dynamic>>? objects,
    List<Map<String, dynamic>>? wallImages,
    ApiStatus? status,
    bool? isExecutable,
    bool? isAIImage,
    double? height,
    double? width,
    double? area,
    String? measurementImagePath,
    bool? savingDataLocally,
  }) {
    return WallState(
      status: status ?? this.status,
      objects: objects ?? this.objects,
      wallImages: wallImages ?? this.wallImages,
      isExecutable: isExecutable ?? this.isExecutable,
      isAIImage: isAIImage ?? this.isAIImage,
      height: height ?? this.height,
      width: width ?? this.width,
      area: area ?? this.area,
      measurementImagePath: measurementImagePath ?? this.measurementImagePath,
      savingDataLocally: savingDataLocally ?? this.savingDataLocally,
    );
  }

  @override
  List<Object?> get props => [
    status,
    objects,
    wallImages,
    isExecutable,
    isAIImage,
    area,
    height,
    width,
    measurementImagePath,
    savingDataLocally,
  ];
}
