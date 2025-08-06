import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class SetPasswordRepository {
  Future<Either<Failure, Map<String, dynamic>>> setNewPassword(
    Map<String, dynamic> passwordData,
  );
}
