import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class ExecutionWallRepository {
  Either<Failure, Map<String, dynamic>> getLocalWallById(String id);
  Future<Either<Failure, void>> updateLocalWallById({
    required String id,
    required Map<String, dynamic> wall,
  });
  Either<Failure, List<Map<String, dynamic>>> getLocalObjectsByObjectIds(
    List<String> ids,
  );
  Future<Either<Failure, void>> storeObjectLocally({
    required String id,
    required Map<String, dynamic> object,
  });
  Future<Either<Failure, void>> deleteLocalObject(String id);
}
