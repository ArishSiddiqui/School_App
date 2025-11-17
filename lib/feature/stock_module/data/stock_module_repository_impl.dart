import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/error/failure.dart';
import '../../../core/error/exceptions.dart';
import '../presentor/stock_module_repository.dart';
import 'stock_module_data_source.dart';

class StockModuleRepositoryImpl implements StockModuleRepository {
  final StockModuleDataSource dataSource;

  const StockModuleRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, Map<String, dynamic>>> getAllInvetory() async {
    try {
      final response = await dataSource.getAllInvetory();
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
  Future<Either<Failure, Map<String, dynamic>>> getInvetoryDetail({
    required String id,
  }) async {
    try {
      final response = await dataSource.getInvetoryDetail(id: id);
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
  Future<Either<Failure, Map<String, dynamic>>> postBoxScanning({
    required String code,
    required String id,
  }) async {
    try {
      final response = await dataSource.postBoxScanning(code: code, id: id);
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
