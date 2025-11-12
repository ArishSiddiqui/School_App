import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class StockModuleRepository {
  Future<Either<Failure, List<Map<String, dynamic>>>> getAllRaisedIssue();
  Future<Either<Failure, Map<String, dynamic>>> postBoxScanning(String code);
}
