import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class OtherWallRepository {
  Either<Failure, Map<String, dynamic>> getLocalWallById(String id);
  // Either<Failure, Map<String, dynamic>> getLocalPanelById(String id);
  Future<Either<Failure, void>> updateWallLocally({
    required String id,
    required Map<String, dynamic> wall,
  });
  // Either<Failure, List<Map<String, dynamic>>> getLocalPanelsByPanelIds(
  //   List<String> ids,
  // );
  // Future<Either<Failure, void>> updatePanelLocally({
  //   required String id,
  //   required Map<String, dynamic> panel,
  // });
}
