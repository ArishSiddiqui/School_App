import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../presentor/execution_project_repository.dart';
import 'project_data_source.dart';
import 'project_local_data_source.dart';

class ExecutionProjectRepositoryImpl implements ExecutionProjectRepository {
  final ExecutionProjectDataSource dataSource;
  final ExecutionProjectLocalDataSource localDataSource;
  const ExecutionProjectRepositoryImpl({
    required this.dataSource,
    required this.localDataSource,
  });
  @override
  Future<Either<Failure, Map<String, dynamic>>> getProjects(
    String userId,
  ) async {
    try {
      final response = await dataSource.getProjects(userId);
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          ServerFailure('Connection timed out. Please try again.'),
        );
      }
      final message =
          e.response?.data['message'] ?? e.message ?? 'Login failed';
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getPlans(String userId) async {
    try {
      final response = await dataSource.getPlans(userId);
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          ServerFailure('Connection timed out. Please try again.'),
        );
      }
      final message =
          e.response?.data['message'] ?? e.message ?? 'Login failed';
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getLocalProjects() {
    try {
      final response = localDataSource.getProjects();
      return Right(response);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getLocalPlans() {
    try {
      final response = localDataSource.getPlans();
      return Right(response);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createProjectLocally({
    required String id,
    required Map<String, dynamic> project,
  }) async {
    try {
      await localDataSource.createProject(id: id, project: project);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createPlanLocally({
    required String id,
    required Map<String, dynamic> plan,
  }) async {
    try {
      await localDataSource.createPlan(id: id, plan: plan);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createPanelLocally({
    required String id,
    required Map<String, dynamic> panel,
  }) async {
    try {
      await localDataSource.createPanel(id: id, panel: panel);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Either<Failure, Map<String, dynamic>> getLocalPanelByPanelId(String id) {
    try {
      final response = localDataSource.getPanelByPanelID(id);
      return Right(response);
    } on LocalDBException catch (e) {
      return Left(LocalDBFailure(e.message ?? "Local DB exception occured"));
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteLocalPanel(String id) async {
    try {
      await localDataSource.deletePanel(id);
      return const Right(null);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createRoomLocally({
    required String id,
    required Map<String, dynamic> room,
  }) async {
    try {
      await localDataSource.createRoom(id: id, room: room);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Either<Failure, Map<String, dynamic>> getLocalRoomByRoomId(String roomID) {
    try {
      final response = localDataSource.getRoomByRoomID(roomID);
      return Right(response);
    } on LocalDBException catch (e) {
      return Left(LocalDBFailure(e.message ?? "Local DB exception occured"));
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
  Future<Either<Failure, void>> createWallLocally({
    required String id,
    required Map<String, dynamic> wall,
  }) async {
    try {
      await localDataSource.createWall(id: id, wall: wall);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Either<Failure, Map<String, dynamic>> getLocalWallByWallId(String id) {
    try {
      final response = localDataSource.getWallByWallID(id);
      return Right(response);
    } on LocalDBException catch (e) {
      return Left(LocalDBFailure(e.message ?? "Local DB exception occured"));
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
  Either<Failure, List<Map<String, dynamic>>> getLocalPanelsByPanelIds(
    List<String> ids,
  ) {
    try {
      final response = localDataSource.getPanelByPanelIds(ids);
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, Map<String, dynamic>> getLocalPlanByID(String planID) {
    try {
      final response = localDataSource.getPlanByID(planID);
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }
}
