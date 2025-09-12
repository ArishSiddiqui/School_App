import '../../../../config/local_storage/app_local_prefs.dart';
import '../../../../core/error/exceptions.dart';

abstract class ExecutionWallLocalDataSource {
  Map<String, dynamic> getWallById(String id);
  Future<void> updateWall({
    required String id,
    required Map<String, dynamic> wall,
  });
  Future<void> storeObject({
    required String id,
    required Map<String, dynamic> object,
  });
  Future<void> deleteObject(String id);
  List<Map<String, dynamic>> getObjectByObjectIds(List<String> ids);
}

class ExecutionWallLocalDataSourceImpl implements ExecutionWallLocalDataSource {
  final AppLocalPrefs wallDBPref, objectDBPref;
  ExecutionWallLocalDataSourceImpl({
    required this.wallDBPref,
    required this.objectDBPref,
  });
  @override
  Map<String, dynamic> getWallById(String id) {
    final Map<String, dynamic>? wall = wallDBPref.read(id);
    if (wall != null) {
      return wall;
    } else {
      throw LocalDBException('The wall with ID: $id could not be found.');
    }
  }

  @override
  Future<void> updateWall({
    required String id,
    required Map<String, dynamic> wall,
  }) async {
    await wallDBPref.createOrUpdate(id, wall);
  }

  @override
  Future<void> storeObject({
    required String id,
    required Map<String, dynamic> object,
  }) async {
    await objectDBPref.createOrUpdate(id, object);
  }

  @override
  Future<void> deleteObject(String id) async {
    await objectDBPref.delete(id);
  }

  @override
  List<Map<String, dynamic>> getObjectByObjectIds(List<String> ids) {
    List<Map<String, dynamic>> allObjects = [];
    for (String id in ids) {
      final Map<String, dynamic> object = objectDBPref.read(id) ?? {};
      allObjects.add(object);
    }
    return allObjects;
  }
}
