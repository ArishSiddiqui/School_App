import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';

abstract class RaiseIssueRepository {
  // Pre-Recce
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPreRecceProjects();
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPreReccePlans();
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPreRecceRooms();
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPreRecceWalls();

  // Execution
  Either<Failure, List<Map<String, dynamic>>> getAllLocalExecutionProjects();
  Either<Failure, List<Map<String, dynamic>>> getAllLocalExecutionPlans();
  Either<Failure, List<Map<String, dynamic>>> getAllLocalExecutionRooms();
  Either<Failure, List<Map<String, dynamic>>> getAllLocalExecutionWalls();
  Either<Failure, List<Map<String, dynamic>>> getAllLocalExecutionPanels();

  // Post-Recce
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPostRecceProjects();
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPostReccePlans();
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPostRecceRooms();
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPostRecceWalls();
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPostReccePanels();

  // Other
  Either<Failure, List<Map<String, dynamic>>> getAllLocalOtherProjects();
  Either<Failure, List<Map<String, dynamic>>> getAllLocalOtherPlans();
  Either<Failure, List<Map<String, dynamic>>> getAllLocalOtherRooms();
  Either<Failure, List<Map<String, dynamic>>> getAllLocalOtherWalls();
  //
  Future<Either<Failure, List<Map<String, dynamic>>>> getAllRaisedIssue();
}
