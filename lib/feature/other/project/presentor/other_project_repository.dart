import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class OtherProjectRepository {
  Future<Either<Failure, Map<String, dynamic>>> getProjects(String userId);
  Future<Either<Failure, Map<String, dynamic>>> getPlans(String userId);
  Either<Failure, List<Map<String, dynamic>>> getLocalProjects();
  Either<Failure, List<Map<String, dynamic>>> getLocalPlans();
  Future<Either<Failure, void>> createProjectLocally({
    required String id,
    required Map<String, dynamic> project,
  });
  Future<Either<Failure, void>> createPlanLocally({
    required String id,
    required Map<String, dynamic> plan,
  });
  Future<Either<Failure, void>> createRoomLocally({
    required String id,
    required Map<String, dynamic> room,
  });
  Future<Either<Failure, void>> createWallLocally({
    required String id,
    required Map<String, dynamic> wall,
  });
  Either<Failure, Map<String, dynamic>> getLocalPlanByID(String planID);
  // Future<Either<Failure, void>> createPanelLocally({
  //   required String id,
  //   required Map<String, dynamic> panel,
  // });
  // Either<Failure, List<Map<String, dynamic>>> getLocalPanelsByPanelIds(
  //   List<String> ids,
  // );
}
