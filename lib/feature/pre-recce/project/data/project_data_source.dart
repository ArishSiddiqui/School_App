import '../../../../config/dio/dio_config.dart';
import '../../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class ProjectDataSource {
  Future<Map<String, dynamic>> getProjects(String userId);
  Future<Map<String, dynamic>> getPlans(String userId);
  Future<Map<String, dynamic>> uploadConsentForm({
    required String userId,
    required String signaturePath,
    required Map<String, dynamic> formData,
  });
}

class ProjectDataSourceImpl implements ProjectDataSource {
  final DioClient dioClient;
  ProjectDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, dynamic>> getProjects(String userId) async {
    final response = await dioClient.dio.request(
      'MobileApp/GetPasterProjectDetails?Id=$userId',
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
      'MobileApp/GetPasterPlanDetails?Id=$userId',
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

  @override
  Future<Map<String, dynamic>> uploadConsentForm({
    required String userId,
    required String signaturePath,
    required Map<String, dynamic> formData,
  }) async {
    Map<String, dynamic> tData = {
      'PrincipalSignature': [
        await MultipartFile.fromFile(
          signaturePath,
          filename: signaturePath.split("/").last,
        ),
      ],
    };
    tData.addAll(formData);
    var data = FormData.fromMap(tData);
    final response = await dioClient.dio.request(
      'MobileApp/CreateSchoolConsert',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to upload Consent Form",
        );
      }
    } else {
      throw const ServerException('Failed to upload consent form');
    }
  }
}
