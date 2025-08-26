import '../../../../config/local_storage/app_local_prefs.dart';

abstract class RoomLocalDataSource {
  List<Map<String, dynamic>> getRoomsBySchoolID(int shoolID);
  Future<void> deleteRoom(String id);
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
  Future<void> deleteRoom(String id) async {
    await roomDBPref.delete(id);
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
