import 'dart:convert';

import '../../../config/dio/dio_config.dart';
import '../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class HomeDataSource {
  Future<List<Map<String, dynamic>>> getMasterData(String name);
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
}
