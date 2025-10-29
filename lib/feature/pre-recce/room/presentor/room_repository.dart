import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class RoomRepository {
  Future<Either<Failure, Map<String, dynamic>>> uploadVideo({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Either<Failure, Map<String, dynamic>>> uploadImage({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Either<Failure, Map<String, dynamic>>> uploadDXF({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Either<Failure, Map<String, dynamic>>> uploadRoomData({
    required Map<String, dynamic> roomData,
  });
  Either<Failure, Map<String, dynamic>> getLocalRoomByRoomId(String roomID);
  Either<Failure, Map<String, dynamic>> getLocalWallByWallId(String wallID);
  Either<Failure, List<Map<String, dynamic>>> getLocalRoomsBySchoolId(
    int schoolID,
  );
  Either<Failure, List<Map<String, dynamic>>> getLocalWallsByWallIds(
    List<String> ids,
  );
  Future<Either<Failure, void>> deleteLocalRoom(String id);
  Future<Either<Failure, void>> deleteLocalWall(String id);
  Future<Either<Failure, void>> storeRoomLocally({
    required String id,
    required Map<String, dynamic> room,
  });
  Future<Either<Failure, void>> storeWallLocally({
    required String id,
    required Map<String, dynamic> wall,
  });
}
