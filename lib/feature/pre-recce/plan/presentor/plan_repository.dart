import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class PlanRepository {
  Either<Failure, List<Map<String, dynamic>>> getLocalPlans();
}
