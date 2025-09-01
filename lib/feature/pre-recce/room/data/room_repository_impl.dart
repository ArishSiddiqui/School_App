import 'package:dartz/dartz.dart';
// import 'package:dio/dio.dart';

// import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
// import 'room_data_source.dart';
import '../presentor/room_repository.dart';
import 'room_local_data_source.dart';

class RoomRepositoryImpl implements RoomRepository {
  // final RoomDataSource dataSource;
  final RoomLocalDataSource localDataSource;
  const RoomRepositoryImpl({
    // required this.dataSource,
    required this.localDataSource,
  });
  // @override
  // Future<Either<Failure, Map<String, dynamic>>> getProjects(
  //   String userId,
  // ) async {
  //   try {
  //     final response = await dataSource.getProjects(userId);
  //     return Right(response);
  //   } on ServerException catch (e) {
  //     return Left(ServerFailure(e.message));
  //   } on DioException catch (e) {
  //     if (e.type == DioExceptionType.connectionTimeout ||
  //         e.type == DioExceptionType.receiveTimeout) {
  //       return const Left(
  //         ServerFailure('Connection timed out. Please try again.'),
  //       );
  //     }
  //     final message =
  //         e.response?.data['message'] ?? e.message ?? 'Login failed';
  //     return Left(ServerFailure(message));
  //   } catch (e) {
  //     return Left(ServerFailure(e.toString()));
  //   }
  // }

  // @override
  // Future<Either<Failure, Map<String, dynamic>>> getPlans(String userId) async {
  //   try {
  //     final response = await dataSource.getPlans(userId);
  //     return Right(response);
  //   } on ServerException catch (e) {
  //     return Left(ServerFailure(e.message));
  //   } on DioException catch (e) {
  //     if (e.type == DioExceptionType.connectionTimeout ||
  //         e.type == DioExceptionType.receiveTimeout) {
  //       return const Left(
  //         ServerFailure('Connection timed out. Please try again.'),
  //       );
  //     }
  //     final message =
  //         e.response?.data['message'] ?? e.message ?? 'Login failed';
  //     return Left(ServerFailure(message));
  //   } catch (e) {
  //     return Left(ServerFailure(e.toString()));
  //   }
  // }

  @override
  Either<Failure, List<Map<String, dynamic>>> getLocalRoomsBySchoolId(
    int schoolID,
  ) {
    try {
      final response = localDataSource.getRoomsBySchoolID(schoolID);
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getLocalWallsByWallIds(
    List<String> ids,
  ) {
    try {
      final response = localDataSource.getWallByWallIds(ids);
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteLocalRoom(String id) async {
    try {
      await localDataSource.deleteRoom(id);
      return const Right(null);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteLocalWall(String id) async {
    try {
      await localDataSource.deleteWall(id);
      return const Right(null);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> storeRoomLocally({
    required String id,
    required Map<String, dynamic> room,
  }) async {
    try {
      await localDataSource.storeRoom(id: id, room: room);
      return const Right(null);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> storeWallLocally({
    required String id,
    required Map<String, dynamic> wall,
  }) async {
    try {
      await localDataSource.storeWall(id: id, wall: wall);
      return const Right(null);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }
}
