import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../presentor/project_repository.dart';
import 'project_data_source.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final ProjectDataSource dataSource;
  const ProjectRepositoryImpl({required this.dataSource});
  @override
  Future<Either<Failure, Map<String, dynamic>>> login(
    Map<String, dynamic> loginData,
  ) async {
    try {
      final response = await dataSource.login(loginData);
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
}
