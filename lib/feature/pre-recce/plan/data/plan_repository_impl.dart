import 'package:dartz/dartz.dart';
// import 'package:dio/dio.dart';

// import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../presentor/plan_repository.dart';
// import 'plan_data_source.dart';
import 'plan_local_data_source.dart';

class PlanRepositoryImpl implements PlanRepository {
  // final PlanDataSource dataSource;
  final PlanLocalDataSource localDataSource;
  const PlanRepositoryImpl({
    // required this.dataSource,
    required this.localDataSource,
  });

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
