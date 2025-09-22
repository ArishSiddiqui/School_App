import '../../../../config/dio/dio_config.dart';
import '../../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class ExecutionProjectDataSource {
  Future<Map<String, dynamic>> getProjects(String userId);
  Future<Map<String, dynamic>> getPlans(String userId);
}

class ExecutionProjectDataSourceImpl implements ExecutionProjectDataSource {
  final DioClient dioClient;
  ExecutionProjectDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, dynamic>> getProjects(String userId) async {
    final response = await dioClient.dio.request(
      'MobileApp/GetExecPasterProjectDetails?Id=$userId',
      options: Options(method: 'POST'),
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to get projects",
        );
      }
    } else {
      throw const ServerException('Failed to get Projects');
    }
  }

  @override
  Future<Map<String, dynamic>> getPlans(String userId) async {
    final response = await dioClient.dio.request(
      'MobileApp/GetExecutionPlanDetails?PasterId=$userId',
      options: Options(method: 'POST'),
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to get plans",
        );
      }
    } else {
      throw const ServerException('Failed to get Plans');
    }
  }
}
