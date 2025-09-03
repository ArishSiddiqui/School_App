import '../../../../config/dio/dio_config.dart';
import '../../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class RoomDataSource {
  Future<Map<String, dynamic>> uploadVideo({
    required String path,
    required Map<String, dynamic> postData,
  });
  Future<Map<String, dynamic>> uploadImage({
    required String path,
    required Map<String, dynamic> postData,
  });
}

class RoomDataSourceImpl implements RoomDataSource {
  final DioClient dioClient;
  RoomDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, dynamic>> uploadVideo({
    required String path,
    required Map<String, dynamic> postData,
  }) async {
    Map<String, dynamic> formData = {
      'files': [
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
      throw const ServerException('Failed to get Projects');
    }
  }

  @override
  Future<Map<String, dynamic>> uploadImage({
    required String path,
    required Map<String, dynamic> postData,
  }) async {
    Map<String, dynamic> formData = {
      'files': [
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
      throw const ServerException('Failed to get Plans');
    }
  }
}
