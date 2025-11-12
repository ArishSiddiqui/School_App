import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../config/dio/dio_config.dart';
import '../../../core/const/app_const.dart';
import '../../../core/error/exceptions.dart';

abstract class StockModuleDataSource {
  Future<List<Map<String, dynamic>>> getIssueHistory();
  Future<Map<String, dynamic>> postBoxScanning(String code);
}

class StockModuleDataSourceImpl implements StockModuleDataSource {
  final DioClient dioClient;
  StockModuleDataSourceImpl({required this.dioClient});

  @override
  Future<List<Map<String, dynamic>>> getIssueHistory() async {
    // final response = await dioClient.dio.request(
    //   'MobileApp/UpdateExecutionData',
    //   options: Options(method: 'POST'),
    // );
    // if (response.statusCode == 200) {
    //   if (response.data["status"] == 200) {
    //     return response.data as Map<String, dynamic>;
    //   } else {
    //     throw ServerException(
    //       response.data["message"] ?? "Failed to get raised issue data",
    //     );
    //   }
    // } else {
    //   throw const ServerException('Failed to get Raised Issue Data');
    // }
    /// Spoofing API have to delete it later
    await Future.delayed(const Duration(seconds: 2));
    // throw const ServerException('Failed to get raised issue data');
    return [
      {
        'Date': '10/02/2003',
        'Ticked id': '123',
        'project': 'Navneet',
        'school': 'Cimt',
        'assist': 'Yash',
        'Description': 'BOX-001',
        'Status': '5',
        'close data': '25/02/2005',
        'scan': '',
      },
      {
        'Date': '15/03/2004',
        'Ticked id': '124',
        'project': 'Saraswati',
        'school': 'XYZ School',
        'assist': 'Rahul',
        'Description': 'BOX-002',
        'Status': '3',
        'close data': '01/04/2005',
        'scan': '',
      },
      {
        'Date': '10/02/2003',
        'Ticked id': '123',
        'project': 'Navneet',
        'school': 'Cimt',
        'assist': 'Yash',
        'Description': 'BOX-001',
        'Status': '5',
        'close data': '25/02/2005',
        'scan': '',
      },
      {
        'Date': '15/03/2004',
        'Ticked id': '124',
        'project': 'Saraswati',
        'school': 'XYZ School',
        'assist': 'Rahul',
        'Description': 'BOX-002',
        'Status': '3',
        'close data': '01/04/2005',
        'scan': '',
      },
      {
        'Date': '10/02/2003',
        'Ticked id': '123',
        'project': 'Navneet',
        'school': 'Cimt',
        'assist': 'Yash',
        'Description': 'BOX-001',
        'Status': '5',
        'close data': '25/02/2005',
        'scan': '',
      },
      {
        'Date': '15/03/2004',
        'Ticked id': '124',
        'project': 'Saraswati',
        'school': 'XYZ School',
        'assist': 'Rahul',
        'Description': 'BOX-002',
        'Status': '3',
        'close data': '01/04/2005',
        'scan': '',
      },
      {
        'Date': '10/02/2003',
        'Ticked id': '123',
        'project': 'Navneet',
        'school': 'Cimt',
        'assist': 'Yash',
        'Description': 'BOX-001',
        'Status': '5',
        'close data': '25/02/2005',
        'scan': '',
      },
      {
        'Date': '15/03/2004',
        'Ticked id': '124',
        'project': 'Saraswati',
        'school': 'XYZ School',
        'assist': 'Rahul',
        'Description': 'BOX-002',
        'Status': '3',
        'close data': '01/04/2005',
        'scan': '',
      },
      {
        'Date': '10/02/2003',
        'Ticked id': '123',
        'project': 'Navneet',
        'school': 'Cimt',
        'assist': 'Yash',
        'Description': 'BOX-001',
        'Status': '5',
        'close data': '25/02/2005',
        'scan': '',
      },
      {
        'Date': '15/03/2004',
        'Ticked id': '124',
        'project': 'Saraswati',
        'school': 'XYZ School',
        'assist': 'Rahul',
        'Description': 'BOX-002',
        'Status': '3',
        'close data': '01/04/2005',
        'scan': '',
      },
      {
        'Date': '10/02/2003',
        'Ticked id': '123',
        'project': 'Navneet',
        'school': 'Cimt',
        'assist': 'Yash',
        'Description': 'BOX-001',
        'Status': '5',
        'close data': '25/02/2005',
        'scan': '',
      },
      {
        'Date': '15/03/2004',
        'Ticked id': '124',
        'project': 'Saraswati',
        'school': 'XYZ School',
        'assist': 'Rahul',
        'Description': 'BOX-002',
        'Status': '3',
        'close data': '01/04/2005',
        'scan': '',
      },
      {
        'Date': '10/02/2003',
        'Ticked id': '123',
        'project': 'Navneet',
        'school': 'Cimt',
        'assist': 'Yash',
        'Description': 'BOX-001',
        'Status': '5',
        'close data': '25/02/2005',
        'scan': '',
      },
      {
        'Date': '15/03/2004',
        'Ticked id': '124',
        'project': 'Saraswati',
        'school': 'XYZ School',
        'assist': 'Rahul',
        'Description': 'BOX-002',
        'Status': '3',
        'close data': '01/04/2005',
        'scan': '',
      },
      {
        'Date': '10/02/2003',
        'Ticked id': '123',
        'project': 'Navneet',
        'school': 'Cimt',
        'assist': 'Yash',
        'Description': 'BOX-001',
        'Status': '5',
        'close data': '25/02/2005',
        'scan': '',
      },
      {
        'Date': '15/03/2004',
        'Ticked id': '124',
        'project': 'Saraswati',
        'school': 'XYZ School',
        'assist': 'Rahul',
        'Description': 'BOX-002',
        'Status': '3',
        'close data': '01/04/2005',
        'scan': '',
      },
    ];

    ///Till here
  }

  @override
  Future<Map<String, dynamic>> postBoxScanning(String code) async {
    var data = json.encode({"boxCode": code, "userId": userID});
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
