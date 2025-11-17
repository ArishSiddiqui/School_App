import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class StockModuleRepository {
  Future<Either<Failure, Map<String, dynamic>>> getAllInvetory();
  Future<Either<Failure, Map<String, dynamic>>> getInvetoryDetail({
    required String id,
  });
  Future<Either<Failure, Map<String, dynamic>>> postBoxScanning({
    required String code,
    required String id,
  });
}
