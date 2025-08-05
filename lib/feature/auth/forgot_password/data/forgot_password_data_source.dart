import 'dart:convert';

import '../../../../config/dio/dio_config.dart';
import '../../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class ForgotPasswordDataSource {
  Future<Map<String, dynamic>> getOtp(Map<String, dynamic> forgotData);
}

class ForgotPasswordDataSourceImpl implements ForgotPasswordDataSource {
  final DioClient dioClient;
  ForgotPasswordDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, dynamic>> getOtp(Map<String, dynamic> forgotData) async {
    var data = json.encode(forgotData);
    final response = await dioClient.dio.request(
      'MobileApp/MobilePasterRetrieveOtp',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(response.data["message"] ?? "Failed to sent Otp");
      }
    } else {
      throw const ServerException('Failed to send OTP');
    }
  }
}
