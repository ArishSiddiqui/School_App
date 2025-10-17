import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../presentor/other_project_repository.dart';
import 'other_data_source.dart';
import 'other_local_data_source.dart';

class OtherProjectRepositoryImpl implements OtherProjectRepository {
  final OtherProjectDataSource dataSource;
  final OtherProjectLocalDataSource localDataSource;
  const OtherProjectRepositoryImpl({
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

  // @override
  // Future<Either<Failure, void>> createPanelLocally({
  //   required String id,
  //   required Map<String, dynamic> panel,
  // }) async {
  //   try {
  //     await localDataSource.createPanel(id: id, panel: panel);
  //     return const Right(null);
  //   } catch (e) {
  //     return Left(ServerFailure(e.toString()));
  //   }
  // }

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

  @override
  Either<Failure, Map<String, dynamic>> getLocalPlanByID(String planID) {
    try {
      final response = localDataSource.getPlanByID(planID);
      return Right(response);
    } on LocalDBException catch (e) {
      return Left(
        LocalDBFailure(e.message ?? "Failed to get Local Plan by ID : $planID"),
      );
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }
}
