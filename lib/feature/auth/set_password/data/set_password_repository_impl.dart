import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../presentor/set_password_repository.dart';
import 'set_password_data_source.dart';

class SetPasswordRepositoryImpl implements SetPasswordRepository {
  final SetPasswordDataSource dataSource;
  const SetPasswordRepositoryImpl({required this.dataSource});
  @override
  Future<Either<Failure, Map<String, dynamic>>> setNewPassword(
    Map<String, dynamic> passwordData,
  ) async {
    try {
      final characters = await dataSource.setNewPassword(passwordData);
      return Right(characters);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          ServerFailure('Connection timed out. Please try again.'),
        );
      }
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
