import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class RoomRepository {
  // Future<Either<Failure, Map<String, dynamic>>> getProjects(String userId);
  // Future<Either<Failure, Map<String, dynamic>>> getPlans(String userId);
  Either<Failure, List<Map<String, dynamic>>> getLocalRoomsBySchoolId(
    int schoolID,
  );
  Future<Either<Failure, void>> deleteLocalRoom(String id);
  Future<Either<Failure, void>> storeRoomLocally({
    required String id,
    required Map<String, dynamic> room,
  });
  Future<Either<Failure, void>> storeWallLocally({
    required String id,
    required Map<String, dynamic> wall,
  });
}
