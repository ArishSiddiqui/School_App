import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../presentor/set_password_repository.dart';
import 'set_password_data_source.dart';
import 'model/character_model.dart';

class SetPasswordRepositoryImpl implements SetPasswordRepository {
  final SetPasswordDataSource dataSource;
  const SetPasswordRepositoryImpl({required this.dataSource});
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
