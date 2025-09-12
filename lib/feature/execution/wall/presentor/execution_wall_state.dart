import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class ExecutionWallState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> objects;
  final List<Map<String, dynamic>> wallImages;
  final bool isExecutable;
  final double? height;
  final double? width;
  final double? area;
  const ExecutionWallState({
    this.status = ApiStatus.initial,
    this.objects = const <Map<String, dynamic>>[],
    this.wallImages = const <Map<String, dynamic>>[],
    this.isExecutable = true,
    this.height,
    this.width,
    this.area,
  });

  ExecutionWallState copywith({
    List<Map<String, dynamic>>? objects,
    List<Map<String, dynamic>>? wallImages,
    ApiStatus? status,
    bool? isExecutable,
    double? height,
    double? width,
    double? area,
  }) {
    return ExecutionWallState(
      status: status ?? this.status,
      objects: objects ?? this.objects,
      wallImages: wallImages ?? this.wallImages,
      isExecutable: isExecutable ?? this.isExecutable,
      height: height ?? this.height,
      width: width ?? this.width,
      area: area ?? this.area,
    );
  }

  @override
  List<Object?> get props => [
    status,
    objects,
    wallImages,
    isExecutable,
    area,
    height,
    width,
  ];
}
