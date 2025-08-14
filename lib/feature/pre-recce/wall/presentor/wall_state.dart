import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class WallState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> objects;
  final bool isExecutable;
  final double? area;
  const WallState({
    this.status = ApiStatus.initial,
    this.objects = const <Map<String, dynamic>>[],
    this.isExecutable = true,
    this.area,
  });

  WallState copywith({
    List<Map<String, dynamic>>? objects,
    ApiStatus? status,
    bool? isExecutable,
    double? area,
  }) {
    return WallState(
      status: status ?? this.status,
      objects: objects ?? this.objects,
      isExecutable: isExecutable ?? this.isExecutable,
      area: area ?? this.area,
    );
  }

  @override
  List<Object?> get props => [status, objects, isExecutable, area];
}
