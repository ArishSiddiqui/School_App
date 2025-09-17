import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class ExecutionRoomRepository {
  Either<Failure, Map<String, dynamic>> getLocalRoomByRoomId(String roomID);
  Either<Failure, List<Map<String, dynamic>>> getLocalRoomsByRoomIDs(
    List<String> ids,
  );
  Either<Failure, List<Map<String, dynamic>>> getLocalWallsByWallIds(
    List<String> ids,
  );
  Future<Either<Failure, void>> updateRoomLocally({
    required String id,
    required Map<String, dynamic> room,
  });
}
