import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

class NetworkChecker {
  static final Dio _dio = Dio(BaseOptions(connectTimeout: duration));

  static const Duration duration = Duration(seconds: 3);

  /// Returns true if device has actual internet access
  static Future<bool> hasInternetConnection() async {
    final connectivityResult = await Connectivity().checkConnectivity();

    if (connectivityResult.contains(ConnectivityResult.none)) {
      return false;
    }

    // Optional: check if really connected to the internet
    try {
      final response = await _dio.get(
        'https://www.google.com',
        options: Options(sendTimeout: duration, receiveTimeout: duration),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
