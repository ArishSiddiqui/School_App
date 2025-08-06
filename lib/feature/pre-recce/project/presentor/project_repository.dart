import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class ProjectRepository {
  Future<Either<Failure, Map<String, dynamic>>> login(
    Map<String, dynamic> loginData,
  );
}
