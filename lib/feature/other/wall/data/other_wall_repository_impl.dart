import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../presentor/other_wall_repository.dart';
import 'other_wall_local_data_source.dart';

class OtherWallRepositoryImpl implements OtherWallRepository {
  final OtherWallLocalDataSource localDataSource;
  const OtherWallRepositoryImpl({required this.localDataSource});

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
  Future<Either<Failure, void>> updateWallLocally({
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

  // @override
  // Either<Failure, List<Map<String, dynamic>>> getLocalPanelsByPanelIds(
  //   List<String> ids,
  // ) {
  //   try {
  //     final response = localDataSource.getPanelByPanelIds(ids);
  //     return Right(response);
  //   } catch (e) {
  //     return Left(LocalDBFailure(e.toString()));
  //   }
  // }

  // @override
  // Future<Either<Failure, void>> updatePanelLocally({
  //   required String id,
  //   required Map<String, dynamic> panel,
  // }) async {
  //   try {
  //     await localDataSource.updatePanel(id: id, panel: panel);
  //     return const Right(null);
  //   } catch (e) {
  //     return Left(LocalDBFailure(e.toString()));
  //   }
  // }

  // @override
  // Either<Failure, Map<String, dynamic>> getLocalPanelById(String id) {
  //   try {
  //     final response = localDataSource.getPanelById(id);
  //     return Right(response);
  //   } on LocalDBException catch (e) {
  //     return Left(
  //       LocalDBFailure(e.message ?? "Failed to get wall from Local DB"),
  //     );
  //   } catch (e) {
  //     return Left(LocalDBFailure(e.toString()));
  //   }
  // }
}
