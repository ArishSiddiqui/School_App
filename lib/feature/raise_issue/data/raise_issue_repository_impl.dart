import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/error/failure.dart';
import '../../../core/error/exceptions.dart';
import '../presentor/raise_issue_repository.dart';
import 'raise_issue_data_source.dart';
import 'raise_issue_local_data_source.dart';

class RaiseIssueRepositoryImpl implements RaiseIssueRepository {
  final RaiseIssueDataSource dataSource;
  final RaiseIssueLocalDataSource localDataSource;

  const RaiseIssueRepositoryImpl({
    required this.dataSource,
    required this.localDataSource,
  });

  // Pre-Recce
  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPreRecceProjects() {
    try {
      final response = localDataSource.getAllPreRecceProjects();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPreReccePlans() {
    try {
      final response = localDataSource.getAllPreReccePlans();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPreRecceRooms() {
    try {
      final response = localDataSource.getAllPreRecceRooms();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPreRecceWalls() {
    try {
      final response = localDataSource.getAllPreRecceWalls();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  // Execution
  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalExecutionProjects() {
    try {
      final response = localDataSource.getAllExecutionProjects();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalExecutionPlans() {
    try {
      final response = localDataSource.getAllExecutionPlans();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalExecutionRooms() {
    try {
      final response = localDataSource.getAllExecutionRooms();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalExecutionWalls() {
    try {
      final response = localDataSource.getAllExecutionWalls();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalExecutionPanels() {
    try {
      final response = localDataSource.getAllExecutionPanels();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  // Post-Recce
  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPostRecceProjects() {
    try {
      final response = localDataSource.getAllPostRecceProjects();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPostReccePlans() {
    try {
      final response = localDataSource.getAllPostReccePlans();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPostRecceRooms() {
    try {
      final response = localDataSource.getAllPostRecceRooms();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPostRecceWalls() {
    try {
      final response = localDataSource.getAllPostRecceWalls();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalPostReccePanels() {
    try {
      final response = localDataSource.getAllPostReccePanels();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  // Other
  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalOtherPlans() {
    try {
      final response = localDataSource.getAllOtherPlans();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalOtherProjects() {
    try {
      final response = localDataSource.getAllOtherProjects();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalOtherRooms() {
    try {
      final response = localDataSource.getAllOtherRooms();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<Map<String, dynamic>>> getAllLocalOtherWalls() {
    try {
      final response = localDataSource.getAllOtherWalls();
      return Right(response);
    } catch (e) {
      return Left(LocalDBFailure(e.toString()));
    }
  }

  //

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>>
  getAllRaisedIssue() async {
    try {
      final response = await dataSource.getIssueHistory();
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const Left(
          ServerFailure('Connection timed out. Please try again.'),
        );
      }
      final message =
          e.response?.data['message'] ?? e.message ?? 'Login failed';
      return Left(ServerFailure(message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
