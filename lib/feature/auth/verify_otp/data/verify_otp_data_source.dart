import '../../../../config/dio/dio_config.dart';
import '../../../../core/error/exceptions.dart';
import 'package:dio/dio.dart';

abstract class VerfiyOtpDataSource {
  Future<Map<String, dynamic>> verifyOtp(String otp);
}

class VerfiyOtpDataSourceImpl implements VerfiyOtpDataSource {
  final DioClient dioClient;
  VerfiyOtpDataSourceImpl({required this.dioClient});

  @override
  Future<Map<String, dynamic>> verifyOtp(String otp) async {
    final response = await dioClient.dio.request(
      'MobileApp/VerifyPasterOtp/$otp',
      options: Options(method: 'POST'),
    );
    if (response.statusCode == 200) {
      if (response.data["status"] == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          response.data["message"] ?? "Failed to verify Otp",
        );
      }
    } else {
      throw const ServerException('Failed to Verify OTP');
    }
  }
}
