import '../../../../config/dio/dio_config.dart';
// import '../../../../core/error/exceptions.dart';
// import 'package:dio/dio.dart';

abstract class PlanDataSource {
  // Future<Map<String, dynamic>> getProjects(String userId);
  // Future<Map<String, dynamic>> getPlans(String userId);
}

class PlanDataSourceImpl implements PlanDataSource {
  final DioClient dioClient;
  PlanDataSourceImpl({required this.dioClient});

  // @override
  // Future<Map<String, dynamic>> getProjects(String userId) async {
  //   final response = await dioClient.dio.request(
  //     'MobileApp/GetPasterProjectDetails?Id=$userId',
  //     options: Options(method: 'POST'),
  //   );
  //   if (response.statusCode == 200) {
  //     if (response.data["status"] == 200) {
  //       return response.data as Map<String, dynamic>;
  //     } else {
  //       throw ServerException(
  //         response.data["message"] ?? "Failed to get projects",
  //       );
  //     }
  //   } else {
  //     throw const ServerException('Failed to get Projects');
  //   }
  // }

  // @override
  // Future<Map<String, dynamic>> getPlans(String userId) async {
  //   final response = await dioClient.dio.request(
  //     'MobileApp/GetPasterPlanDetails?Id=$userId',
  //     options: Options(method: 'POST'),
  //   );
  //   if (response.statusCode == 200) {
  //     if (response.data["status"] == 200) {
  //       return response.data as Map<String, dynamic>;
  //     } else {
  //       throw ServerException(
  //         response.data["message"] ?? "Failed to get plans",
  //       );
  //     }
  //   } else {
  //     throw const ServerException('Failed to get Plans');
  //   }
  // }
}
