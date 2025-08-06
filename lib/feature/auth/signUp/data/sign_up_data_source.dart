import 'dart:convert';

import '../../../../config/dio/dio_config.dart';
import '../../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class SignUpDataSource {
  Future<Map<String, dynamic>> signUp(Map<String, dynamic> signUpData);
  Future<Map<String, dynamic>> updateSignUp(
    Map<String, dynamic> updateSignUpData,
  );
}

class SignUpDataSourceImpl implements SignUpDataSource {
  final DioClient dioClient;
  SignUpDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, dynamic>> signUp(Map<String, dynamic> signUpData) async {
    var data = json.encode(signUpData);
    final response = await dioClient.dio.request(
      'MobileApp/RegisterPaster',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(response.data["message"] ?? "Failed to sign up");
      }
    } else {
      throw const ServerException('Failed to Signup');
    }
  }

  @override
  Future<Map<String, dynamic>> updateSignUp(
    Map<String, dynamic> updateSignUpData,
  ) async {
    var data = json.encode(updateSignUpData);
    final response = await dioClient.dio.request(
      'MobileApp/UpdatePasterUid',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to update sign up",
        );
      }
    } else {
      throw const ServerException('Failed to update Signup');
    }
  }
}
