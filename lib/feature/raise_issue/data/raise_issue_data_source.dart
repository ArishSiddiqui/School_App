import 'dart:convert';

import '../../../../config/dio/dio_config.dart';
import '../../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class RaiseIssueDataSource {
  Future<Map<String, dynamic>> uploadVideo({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Map<String, dynamic>> uploadImage({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Map<String, dynamic>> uploadLargeVideo({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Map<String, dynamic>> uploadRoomData({
    required Map<String, dynamic> roomData,
  });
  Future<List<Map<String, dynamic>>> getIssueHistory();
}

class RaiseIssueDataSourceImpl implements RaiseIssueDataSource {
  final DioClient dioClient;
  RaiseIssueDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, dynamic>> uploadVideo({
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
      'Upload/UploadVideo',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to upload video",
        );
      }
    } else {
      throw const ServerException('Failed to Upload Video');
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
  Future<Map<String, dynamic>> uploadLargeVideo({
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
      'Upload/UploadLargeFile',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to upload DXF File",
        );
      }
    } else {
      throw const ServerException('Failed to Upload DXF Fild');
    }
  }

  @override
  Future<Map<String, dynamic>> uploadRoomData({
    required Map<String, dynamic> roomData,
  }) async {
    var data = json.encode(roomData);
    final response = await dioClient.dio.request(
      'MobileApp/UpdateExecutionData',
      options: Options(method: 'POST'),
      data: data,
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to upload room data",
        );
      }
    } else {
      throw const ServerException('Failed to Upload Room Data');
    }
  }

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
}
