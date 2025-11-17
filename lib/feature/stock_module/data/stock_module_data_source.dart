import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../config/dio/dio_config.dart';
import '../../../core/const/app_const.dart';
import '../../../core/error/exceptions.dart';

abstract class StockModuleDataSource {
  Future<Map<String, dynamic>> getAllInvetory();
  Future<Map<String, dynamic>> getInvetoryDetail({required String id});
  Future<Map<String, dynamic>> postBoxScanning({
    required String code,
    required String id,
  });
}

class StockModuleDataSourceImpl implements StockModuleDataSource {
  final DioClient dioClient;
  StockModuleDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, dynamic>> getAllInvetory() async {
    final response = await dioClient.dio.request(
      'Stock/GetAllStockDetails?UserId=$userID&ProjectType=SchoolApp',
      options: Options(method: 'POST'),
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to get all inventory data",
        );
      }
    } else {
      throw const ServerException('Failed to get All Inventory Data');
    }
  }

  @override
  Future<Map<String, dynamic>> getInvetoryDetail({required String id}) async {
    final response = await dioClient.dio.request(
      'MobileApp/GetLogisticChallanBoxData?LogisticId=$id',
      options: Options(method: 'POST'),
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to get all inventory data",
        );
      }
    } else {
      throw const ServerException('Failed to get All Inventory Data');
    }
  }

  @override
  Future<Map<String, dynamic>> postBoxScanning({
    required String code,
    required String id,
  }) async {
    var data = json.encode({
      "boxCode": code,
      "userId": userID,
      "logisticId": id,
    });
    final response = await dioClient.dio.request(
      'MobileApp/BoxScanning',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to post box data",
        );
      }
    } else {
      throw const ServerException('Failed to post Box Data');
    }
  }
}
