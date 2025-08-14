import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../presentor/wall_repository.dart';
import 'wall_local_data_source.dart';

class WallRepositoryImpl implements WallRepository {
  final WallLocalDataSource localDataSource;
  const WallRepositoryImpl({required this.localDataSource});

  @override
  Either<Failure, List<Map<String, dynamic>>> getLocalPlans() {
    try {
      final response = localDataSource.getPlans();
      return Right(response);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
