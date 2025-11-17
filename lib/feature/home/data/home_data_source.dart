import 'dart:convert';

import '../../../config/dio/dio_config.dart';
import '../../../core/const/app_const.dart';
import '../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class HomeDataSource {
  Future<List<Map<String, dynamic>>> getMasterData(String name);
  Future<Map<String, dynamic>> uploadLog({
    required Map<String, dynamic> logData,
    required String filePath,
  });
}

class HomeDataSourceImpl implements HomeDataSource {
  final DioClient dioClient;
  HomeDataSourceImpl({required this.dioClient});

  @override
  Future<List<Map<String, dynamic>>> getMasterData(String name) async {
    var data = json.encode(name);
    final response = await dioClient.dio.request(
      'CommonServices/GetDropdown',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return List<Map<String, dynamic>>.from(response.data["data"]);
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to get master data",
        );
      }
    } else {
      throw const ServerException('Failed to get Master data');
    }
  }

  @override
  Future<Map<String, dynamic>> uploadLog({
    required Map<String, dynamic> logData,
    required String filePath,
  }) async {
    Map<String, dynamic> formData = {
      'LogFile': [
        await MultipartFile.fromFile(
          filePath,
          filename: filePath.split("/").last,
        ),
      ],
    };
    formData.addAll(logData);
    var data = FormData.fromMap(formData);
    var dio = Dio();
    final response = await dio.request(
      '${AppConst.baseUrl}MobileApp/UploadMobileLogs',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to upload log file",
        );
      }
    } else {
      throw const ServerException('Failed to upload Log File');
    }
  }
}
