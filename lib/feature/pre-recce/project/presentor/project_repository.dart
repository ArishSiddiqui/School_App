import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class ProjectRepository {
  Future<Either<Failure, Map<String, dynamic>>> getProjects(String userId);
  Future<Either<Failure, Map<String, dynamic>>> getPlans(String userId);
  Either<Failure, List<Map<String, dynamic>>> getLocalProjects();
  Either<Failure, List<Map<String, dynamic>>> getLocalPlans();
  Future<Either<Failure, void>> storeProjectLocally({
    required String id,
    required Map<String, dynamic> project,
  });
  Future<Either<Failure, void>> storePlanLocally({
    required String id,
    required Map<String, dynamic> plan,
  });
  Future<Either<Failure, Map<String, dynamic>>> uploadConsentForm({
    required String signaturePath,
    required Map<String, dynamic> formData,
  });
  Future<Either<Failure, Map<String, dynamic>>> uploadImage({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Either<Failure, Map<String, dynamic>>> uploadVRIData({
    required Map<String, dynamic> vriData,
  });
}
