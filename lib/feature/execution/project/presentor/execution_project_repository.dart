import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class ExecutionProjectRepository {
  Future<Either<Failure, Map<String, dynamic>>> getProjects(String userId);
  Future<Either<Failure, Map<String, dynamic>>> getPlans(String userId);
  Either<Failure, List<Map<String, dynamic>>> getLocalProjects();
  Either<Failure, List<Map<String, dynamic>>> getLocalPlans();
  Either<Failure, Map<String, dynamic>> getLocalPlanByID(String planID);
  Future<Either<Failure, void>> createProjectLocally({
    required String id,
    required Map<String, dynamic> project,
  });
  Future<Either<Failure, void>> createPlanLocally({
    required String id,
    required Map<String, dynamic> plan,
  });
  // Room Operations
  Future<Either<Failure, void>> createRoomLocally({
    required String id,
    required Map<String, dynamic> room,
  });
  Either<Failure, Map<String, dynamic>> getLocalRoomByRoomId(String roomID);
  Future<Either<Failure, void>> deleteLocalRoom(String id);
  // Wall Operations
  Future<Either<Failure, void>> createWallLocally({
    required String id,
    required Map<String, dynamic> wall,
  });
  Either<Failure, Map<String, dynamic>> getLocalWallByWallId(String id);
  Future<Either<Failure, void>> deleteLocalWall(String id);
  // Panel Operations
  Future<Either<Failure, void>> createPanelLocally({
    required String id,
    required Map<String, dynamic> panel,
  });
  Either<Failure, Map<String, dynamic>> getLocalPanelByPanelId(String id);
  Future<Either<Failure, void>> deleteLocalPanel(String id);
  Either<Failure, List<Map<String, dynamic>>> getLocalPanelsByPanelIds(
    List<String> ids,
  );
}
