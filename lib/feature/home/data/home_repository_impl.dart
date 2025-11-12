import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core/error/exceptions.dart';
import '../../../core/error/failure.dart';
import '../presentor/home_repository.dart';
import 'home_data_source.dart';
import 'home_local_data_source.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeDataSource dataSource;
  final HomeLocalDataSource localDataSource;
  const HomeRepositoryImpl({
    required this.dataSource,
    required this.localDataSource,
  });
  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getMasterData(
    String name,
  ) async {
    try {
      final data = await dataSource.getMasterData(name);
      return Right(data);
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
          'Failed to get master data.';
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> uploadLogFile({
    required Map<String, dynamic> logData,
    required String filePath,
  }) async {
    try {
      final data = await dataSource.uploadLog(
        filePath: filePath,
        logData: logData,
      );
      return Right(data);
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
          'Failed to upload user log file.';
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> storeMasterDataLocally({
    required String id,
    required List<Map<String, dynamic>> data,
  }) async {
    try {
      await localDataSource.storeMasterData(id: id, data: data);
      return const Right(null);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getLocalMasterData(String id) {
    try {
      final List<Map<String, dynamic>> data = localDataSource.getMasterData(id);
      return Right(data);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logOutUser() async {
    try {
      await localDataSource.logOut();
      return const Right(null);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, String?> getLogUploadedDateTime() {
    try {
      final String? data = localDataSource.getLogUploadDateTime();
      return Right(data);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateLogUploadedDateTime(
    String dateTime,
  ) async {
    try {
      await localDataSource.updateLogUploadDateTime(dateTime);
      return const Right(null);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }
}
