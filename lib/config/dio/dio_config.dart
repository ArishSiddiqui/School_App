import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/const/app_const.dart';
import '../../core/custom/custom.dart';
import '../../core/logManager/log_manager.dart';

class DioClient {
  late Dio _dio;

  DioClient() {
    const String event = "api_request";
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConst.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(minutes: 3),
        receiveTimeout: const Duration(minutes: 3),
      ),
    );

    // Add interceptors if needed
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Trace event for request
          LogManager.traceEvent(
            event,
            "API Request Initiated",
            metadata: {"path": options.path, "method": options.method},
          );
          // Add headers
          // options.headers['Content-Type'] = 'application/json';
          // You can add other default headers here as well
          if (!kReleaseMode) {
            CustomLogger.p("---Request---");
            CustomLogger.p(options.path, message: "Path");
            CustomLogger.pP(options.headers, message: "Headers");
            CustomLogger.p(options.method, message: "Method");
            if (options.data is FormData) {
              final formData = options.data as FormData;
              CustomLogger.p("---FormData Sent---");
              for (final entry in formData.fields) {
                CustomLogger.p("${entry.key}: ${entry.value}");
              }
              for (final file in formData.files) {
                final multipartFile = file.value;
                CustomLogger.p("File field: ${file.key}");
                CustomLogger.p("Filename: ${multipartFile.filename}");
              }
            } else {
              CustomLogger.pP(
                options.data == null ? null : json.decode(options.data),
                message: "Data Sent",
              );
            }
          }
          return handler.next(options); // Continue with the request
        },
        onResponse: (response, handler) {
          // Trace event for successful response
          LogManager.traceEvent(
            event,
            "API Response Received",
            metadata: {
              "path": response.requestOptions.path,
              "method": response.requestOptions.method,
              "statusCode": response.statusCode,
            },
          );
          if (!kReleaseMode) {
            CustomLogger.p("---Response---");
            CustomLogger.p(response.statusCode, message: "Status Code");
            CustomLogger.pP(response.data, message: "Data Received");
          }
          // Handle the response
          return handler.next(response); // Continue with the response
        },
        onError: (error, handler) {
          // Trace event for error
          LogManager.traceEvent(
            event,
            "API Request Failed",
            metadata: {
              "path": error.requestOptions.path,
              "method": error.requestOptions.method,
              "statusCode": error.response?.statusCode,
            },
          );
          // Handle errors
          if (!kReleaseMode) {
            CustomLogger.p("---Error---");
            CustomLogger.p(error.requestOptions.path, message: "Path");
            CustomLogger.pP(error.requestOptions.headers, message: "Headers");
            CustomLogger.p(error.requestOptions.method, message: "Method");
            CustomLogger.p(error.response?.statusCode, message: "Status Code");
            CustomLogger.pP(error.response?.data, message: "Data Received");
            if (error.requestOptions.data is FormData) {
              final formData = error.requestOptions.data as FormData;
              CustomLogger.p("---FormData Sent---");
              for (final entry in formData.fields) {
                CustomLogger.p("${entry.key}: ${entry.value}");
              }
              for (final file in formData.files) {
                final multipartFile = file.value;
                CustomLogger.p("File field: ${file.key}");
                CustomLogger.p("Filename: ${multipartFile.filename}");
              }
            } else {
              CustomLogger.pP(
                error.requestOptions.data == null
                    ? null
                    : json.decode(error.requestOptions.data),
                message: "Data Sent",
              );
            }
          }
          return handler.next(error); // Continue with the error
        },
      ),
    );
  }

  // Function to update headers dynamically
  void updateHeaders(Map<String, dynamic> headers) {
    _dio.options.headers.addAll(headers);
  }

  Dio get dio => _dio;
}
