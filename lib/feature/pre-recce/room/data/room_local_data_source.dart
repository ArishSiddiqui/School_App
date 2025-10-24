import 'package:can_image/core/error/exceptions.dart';

import '../../../../config/local_storage/app_local_prefs.dart';

abstract class RoomLocalDataSource {
  Map<String, dynamic> getRoomByRoomID(String roomID);
  List<Map<String, dynamic>> getRoomsBySchoolID(int shoolID);
  Map<String, dynamic> getWallByWallID(String wallID);
  List<Map<String, dynamic>> getWallByWallIds(List<String> ids);
  Future<void> deleteRoom(String id);
  Future<void> deleteWall(String id);
  Future<void> storeRoom({
    required String id,
    required Map<String, dynamic> room,
  });
  Future<void> storeWall({
    required String id,
    required Map<String, dynamic> wall,
  });
}

class RoomLocalDataSourceImpl implements RoomLocalDataSource {
  final AppLocalPrefs roomDBPref;
  final AppLocalPrefs wallDBPref;
  RoomLocalDataSourceImpl({required this.roomDBPref, required this.wallDBPref});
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
  Map<String, dynamic> getWallByWallID(String wallID) {
    final Map<String, dynamic>? wall = wallDBPref.read(wallID);
    if (wall != null) {
      return wall;
    } else {
      throw LocalDBException("Failed to find room with id: $wallID");
    }
  }

  @override
  List<Map<String, dynamic>> getRoomsBySchoolID(int schoolID) {
    List<Map<String, dynamic>> allRooms = [];
    final data = roomDBPref.readAll();
    if (data.isNotEmpty) {
      allRooms = data.entries.map((e) {
        return Map<String, dynamic>.from(e.value);
      }).toList();
    }
    final List<Map<String, dynamic>> allRoomsBySchoolID = allRooms
        .where((r) => r["schoolID"] == schoolID)
        .toList();
    return allRoomsBySchoolID;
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
  Future<void> deleteRoom(String id) async {
    await roomDBPref.delete(id);
  }

  @override
  Future<void> deleteWall(String id) async {
    await wallDBPref.delete(id);
  }

  @override
  Future<void> storeRoom({
    required String id,
    required Map<String, dynamic> room,
  }) async {
    await roomDBPref.createOrUpdate(id, room);
  }

  @override
  Future<void> storeWall({
    required String id,
    required Map<String, dynamic> wall,
  }) async {
    await wallDBPref.createOrUpdate(id, wall);
  }
}
