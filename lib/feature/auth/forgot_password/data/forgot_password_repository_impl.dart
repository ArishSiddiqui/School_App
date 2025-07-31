import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../presentor/forgot_password_repository.dart';
import 'forgot_password_source.dart';
import 'model/character_model.dart';

class ForgotPasswordRepositoryImpl implements ForgotPasswordRepository {
  final ForgotPasswordDataSource dataSource;
  const ForgotPasswordRepositoryImpl({required this.dataSource});
  @override
  Future<Either<Failure, List<CharacterModel>>> getCharacters() async {
    try {
      final characters = await dataSource.fetchCharacters();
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
