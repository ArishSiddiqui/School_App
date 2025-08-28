import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class WallRepository {
  Either<Failure, Map<String, dynamic>> getLocalWallById(String id);
  Future<Either<Failure, void>> updateLocalWallById({
    required String id,
    required Map<String, dynamic> wall,
  });
}
