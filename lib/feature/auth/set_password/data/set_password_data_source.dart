import 'dart:convert';

import '../../../../config/dio/dio_config.dart';
import '../../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class SetPasswordDataSource {
  Future<Map<String, dynamic>> setNewPassword(
    Map<String, dynamic> passwordData,
  );
}

class SetPasswordDataSourceImpl implements SetPasswordDataSource {
  final DioClient dioClient;
  SetPasswordDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, dynamic>> setNewPassword(
    Map<String, dynamic> passwordData,
  ) async {
    var data = json.encode(passwordData);
    final response = await dioClient.dio.request(
      'MobileApp/MobilePasterResetPassword',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to update password",
        );
      }
    } else {
      throw const ServerException('Failed to update Password');
    }
  }
}
