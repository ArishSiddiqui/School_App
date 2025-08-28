import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../presentor/wall_repository.dart';
import 'wall_local_data_source.dart';

class WallRepositoryImpl implements WallRepository {
  final WallLocalDataSource localDataSource;
  const WallRepositoryImpl({required this.localDataSource});

  @override
  Either<Failure, Map<String, dynamic>> getLocalWallById(String id) {
    try {
      final response = localDataSource.getWallById(id);
      return Right(response);
    } on LocalDBException catch (e) {
      return Left(
        LocalDBFailure(e.message ?? "Failed to get wall from Local DB"),
      );
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateLocalWallById({
    required String id,
    required Map<String, dynamic> wall,
  }) async {
    try {
      final response = localDataSource.updateWall(id: id, wall: wall);
      return Right(response);
    } on LocalDBException catch (e) {
      return Left(LocalDBFailure(e.message ?? "Failed to update wall"));
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }
}
