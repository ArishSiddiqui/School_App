import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class ForgotPasswordRepository {
  Future<Either<Failure, Map<String, dynamic>>> getOtp(
    Map<String, dynamic> forgotData,
  );
}
