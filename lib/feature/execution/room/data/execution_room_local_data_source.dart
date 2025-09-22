import 'package:can_image/core/error/exceptions.dart';

import '../../../../config/local_storage/app_local_prefs.dart';

abstract class ExecutionRoomLocalDataSource {
  Map<String, dynamic> getRoomByRoomID(String roomID);
  List<Map<String, dynamic>> getRoomsByRoomIDs(List<String> ids);
  List<Map<String, dynamic>> getWallByWallIds(List<String> ids);
  Future<void> updateRoom({
    required String id,
    required Map<String, dynamic> room,
  });
}

class ExecutionRoomLocalDataSourceImpl implements ExecutionRoomLocalDataSource {
  final AppLocalPrefs roomDBPref;
  final AppLocalPrefs wallDBPref;
  ExecutionRoomLocalDataSourceImpl({
    required this.roomDBPref,
    required this.wallDBPref,
  });
  @override
  Map<String, dynamic> getRoomByRoomID(String roomID) {
    final Map<String, dynamic>? room = roomDBPref.read(roomID);
    if (room != null) {
      return room;
    } else {
      throw LocalDBException("Failed to find room with id: $roomID");
    }
  }

  @override
  List<Map<String, dynamic>> getRoomsByRoomIDs(List<String> ids) {
    List<Map<String, dynamic>> allRooms = [];
    for (String id in ids) {
      final Map<String, dynamic> room = roomDBPref.read(id) ?? {};
      allRooms.add(room);
    }
    return allRooms;
  }

  @override
  List<Map<String, dynamic>> getWallByWallIds(List<String> ids) {
    List<Map<String, dynamic>> allWalls = [];
    for (String id in ids) {
      final Map<String, dynamic> wall = wallDBPref.read(id) ?? {};
      allWalls.add(wall);
    }
    return allWalls;
  }

  @override
  Future<void> updateRoom({
    required String id,
    required Map<String, dynamic> room,
  }) async {
    Map<String, dynamic> data = roomDBPref.read(id) ?? {};
    data.addAll(room);
    await roomDBPref.createOrUpdate(id, data);
  }
}
