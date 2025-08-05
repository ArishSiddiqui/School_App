import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class VerfiyOtpRepository {
  Future<Either<Failure, Map<String, dynamic>>> verifyOtp(String otp);
}
