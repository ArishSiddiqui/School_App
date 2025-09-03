import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class LoginRepository {
  Future<Either<Failure, Map<String, dynamic>>> login(
    Map<String, dynamic> loginData,
  );
  Future<Either<Failure, void>> updateLocalUserData(
    Map<String, dynamic> userData,
  );
}
