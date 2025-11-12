import 'package:dartz/dartz.dart';

import '../../../core/error/failure.dart';

abstract class HomeRepository {
  Future<Either<Failure, List<Map<String, dynamic>>>> getMasterData(
    String name,
  );
  Future<Either<Failure, Map<String, dynamic>>> uploadLogFile({
    required Map<String, dynamic> logData,
    required String filePath,
  });
  Future<Either<Failure, void>> storeMasterDataLocally({
    required String id,
    required List<Map<String, dynamic>> data,
  });
  Either<Failure, List<Map<String, dynamic>>> getLocalMasterData(String id);
  Either<Failure, String?> getLogUploadedDateTime();
  Future<Either<Failure, void>> updateLogUploadedDateTime(String dateTime);
  Future<Either<Failure, void>> logOutUser();
}
