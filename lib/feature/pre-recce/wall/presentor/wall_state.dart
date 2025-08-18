import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class WallState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> objects;
  final bool isExecutable;
  final double? height;
  final double? width;
  final double? area;
  const WallState({
    this.status = ApiStatus.initial,
    this.objects = const <Map<String, dynamic>>[],
    this.isExecutable = true,
    this.height,
    this.width,
    this.area,
  });

  WallState copywith({
    List<Map<String, dynamic>>? objects,
    ApiStatus? status,
    bool? isExecutable,
    double? height,
    double? width,
    double? area,
  }) {
    return WallState(
      status: status ?? this.status,
      objects: objects ?? this.objects,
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
    isExecutable,
    area,
    height,
    width,
  ];
}
