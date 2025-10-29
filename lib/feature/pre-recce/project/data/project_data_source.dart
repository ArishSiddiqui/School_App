import 'dart:convert';

import '../../../../config/dio/dio_config.dart';
import '../../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class ProjectDataSource {
  Future<Map<String, dynamic>> getProjects(String userId);
  Future<Map<String, dynamic>> getPlans(String userId);
  Future<Map<String, dynamic>> uploadConsentForm({
    required String signaturePath,
    required Map<String, dynamic> formData,
  });
  Future<Map<String, dynamic>> uploadVRIData({
    required Map<String, dynamic> vriData,
  });
  Future<Map<String, dynamic>> uploadImage({
    required String path,
    required Map<String, dynamic> postData,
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
    required String signaturePath,
    required Map<String, dynamic> formData,
  }) async {
    Map<String, dynamic> tData = {
      'PrincipalSignature': await MultipartFile.fromFile(
        signaturePath,
        filename: signaturePath.split("/").last,
      ),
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

  @override
  Future<Map<String, dynamic>> uploadImage({
    required String path,
    required Map<String, dynamic> postData,
  }) async {
    Map<String, dynamic> formData = {
      'File': [
        await MultipartFile.fromFile(path, filename: path.split("/").last),
      ],
    };
    formData.addAll(postData);
    var data = FormData.fromMap(formData);
    final response = await dioClient.dio.request(
      'Upload/UploadImages',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to upload image",
        );
      }
    } else {
      throw const ServerException('Failed to Upload Image');
    }
  }

  @override
  Future<Map<String, dynamic>> uploadVRIData({
    required Map<String, dynamic> vriData,
  }) async {
    var data = json.encode(vriData);
    final response = await dioClient.dio.request(
      'MobileApp/UpdateSchoolVriData',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to upload image",
        );
      }
    } else {
      throw const ServerException('Failed to Upload Image');
    }
  }
}
