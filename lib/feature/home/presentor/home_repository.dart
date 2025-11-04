import 'package:dartz/dartz.dart';

import '../../../core/error/failure.dart';

abstract class HomeRepository {
  Future<Either<Failure, List<Map<String, dynamic>>>> getMasterData(
    String name,
  );
  Future<Either<Failure, void>> storeMasterDataLocally({
    required String id,
    required List<Map<String, dynamic>> data,
  });
  Either<Failure, List<Map<String, dynamic>>> getLocalMasterData(String id);
  Future<Either<Failure, void>> logOutUser();
}
