import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../presentor/login_repository.dart';
import 'login_data_source.dart';
import 'login_local_data_source.dart';

class LoginRepositoryImpl implements LoginRepository {
  final LoginDataSource dataSource;
  final LoginLocalDataSource localDataSource;
  const LoginRepositoryImpl({
    required this.dataSource,
    required this.localDataSource,
  });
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

  @override
  Future<Either<Failure, void>> updateLocalUserData(
    Map<String, dynamic> userData,
  ) async {
    try {
      await localDataSource.updateUserData(userData);
      return const Right(null);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }
}
