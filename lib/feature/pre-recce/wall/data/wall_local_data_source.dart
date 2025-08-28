import '../../../../config/local_storage/app_local_prefs.dart';
import '../../../../core/error/exceptions.dart';

abstract class WallLocalDataSource {
  Map<String, dynamic> getWallById(String id);
  Future<void> updateWall({
    required String id,
    required Map<String, dynamic> wall,
  });
}

class WallLocalDataSourceImpl implements WallLocalDataSource {
  final AppLocalPrefs wallDBPref, objectDBPref;
  WallLocalDataSourceImpl({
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
}
