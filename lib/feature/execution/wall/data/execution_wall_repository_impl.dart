import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../presentor/execution_wall_repository.dart';
import 'execution_wall_local_data_source.dart';

class ExecutionWallRepositoryImpl implements ExecutionWallRepository {
  final ExecutionWallLocalDataSource localDataSource;
  const ExecutionWallRepositoryImpl({required this.localDataSource});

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

  @override
  Either<Failure, List<Map<String, dynamic>>> getLocalObjectsByObjectIds(
    List<String> ids,
  ) {
    try {
      final response = localDataSource.getObjectByObjectIds(ids);
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteLocalObject(String id) async {
    try {
      await localDataSource.deleteObject(id);
      return const Right(null);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> storeObjectLocally({
    required String id,
    required Map<String, dynamic> object,
  }) async {
    try {
      await localDataSource.storeObject(id: id, object: object);
      return const Right(null);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }
}
