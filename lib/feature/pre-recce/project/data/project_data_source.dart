import 'dart:convert';

import '../../../../config/dio/dio_config.dart';
import '../../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class ProjectDataSource {
  Future<Map<String, dynamic>> login(Map<String, dynamic> loginData);
}

class ProjectDataSourceImpl implements ProjectDataSource {
  final DioClient dioClient;
  ProjectDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, dynamic>> login(Map<String, dynamic> loginData) async {
    var data = json.encode(loginData);
    final response = await dioClient.dio.request(
      'MobileApp/LoginUser',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(response.data["message"] ?? "Failed to log in");
      }
    } else {
      throw const ServerException('Failed to Log In');
    }
  }
}
