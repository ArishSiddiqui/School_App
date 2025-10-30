import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../presentor/project_repository.dart';
import 'project_data_source.dart';
import 'project_local_data_source.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final ProjectDataSource dataSource;
  final ProjectLocalDataSource localDataSource;
  const ProjectRepositoryImpl({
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
  Future<Either<Failure, Map<String, dynamic>>> uploadConsentForm({
    required String signaturePath,
    required Map<String, dynamic> formData,
  }) async {
    try {
      final response = await dataSource.uploadConsentForm(
        formData: formData,
        signaturePath: signaturePath,
      );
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
          e.response?.data['message'] ??
          e.message ??
          'Something went wrong. Please try again.';
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> uploadImage({
    required String path,
    required Map<String, dynamic> postData,
  }) async {
    try {
      final response = await dataSource.uploadImage(
        path: path,
        postData: postData,
      );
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
          e.response?.data['message'] ?? e.message ?? 'Failed to Upload Image';
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> uploadVRIData({
    required Map<String, dynamic> vriData,
  }) async {
    try {
      final response = await dataSource.uploadVRIData(vriData: vriData);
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
          e.response?.data['message'] ??
          e.message ??
          'Failed to Upload VRI Data';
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
  Future<Either<Failure, void>> storeProjectLocally({
    required String id,
    required Map<String, dynamic> project,
  }) async {
    try {
      await localDataSource.storeProject(id: id, project: project);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> storePlanLocally({
    required String id,
    required Map<String, dynamic> plan,
  }) async {
    try {
      await localDataSource.storePlan(id: id, plan: plan);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
