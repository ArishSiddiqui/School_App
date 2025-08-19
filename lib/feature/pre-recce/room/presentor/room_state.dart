import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class RoomState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> rooms;
  const RoomState({
    this.status = ApiStatus.initial,
    this.rooms = const <Map<String, dynamic>>[],
  });

  RoomState copywith({List<Map<String, dynamic>>? rooms, ApiStatus? status}) {
    return RoomState(status: status ?? this.status, rooms: rooms ?? this.rooms);
  }

  @override
  List<Object?> get props => [status, rooms];
}
