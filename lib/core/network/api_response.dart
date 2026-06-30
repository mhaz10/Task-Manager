import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiResponse {
  final bool status;
  final int statusCode;
  final dynamic data;
  final String message;

  ApiResponse({
    required this.status,
    required this.statusCode,
    this.data,
    required this.message,
  });

  factory ApiResponse.fromResponse(Response response) {
    final statusCode = response.statusCode ?? 500;
    final isSuccess = statusCode >= 200 && statusCode < 300;

    return ApiResponse(
      status: isSuccess,
      statusCode: statusCode,
      data: response.data,
      message: isSuccess ? 'Success' : _extractErrorMessage(response.data),
    );
  }

  factory ApiResponse.fromError(dynamic error) {
    if (kDebugMode) debugPrint(error.toString());
    if (error is DioException) {
      return ApiResponse(
        status: false,
        data: error.response?.data,
        statusCode: error.response?.statusCode ?? 500,
        message: _handleDioError(error),
      );
    }
    return ApiResponse(
      status: false,
      statusCode: 500,
      message: 'An error occurred.',
    );
  }

  // Supabase error formats vary by endpoint:
  // REST:  { "message": "...", "code": "..." }
  // Auth (older GoTrue):  { "msg": "..." }
  // Auth (newer GoTrue):  { "error": "invalid_grant", "error_description": "..." }
  static String _extractErrorMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final dynamic message = data['error_description'] ??
          data['message'] ??
          data['msg'] ??
          data['error'] ??
          data['hint'];
      if (message is String && message.isNotEmpty) return message;
    }
    return 'An error occurred.';
  }

  static String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout, please try again.';
      case DioExceptionType.sendTimeout:
        return 'Send timeout, please check your internet.';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout, please try again later.';
      case DioExceptionType.badResponse:
        return _handleServerError(error.response);
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      default:
        return 'Unknown error occurred.';
    }
  }

  static String _handleServerError(Response? response) {
    if (response == null) return 'No response from server.';
    final extracted = _extractErrorMessage(response.data);
    if (extracted != 'An error occurred.') return extracted;
    return 'Server error: ${response.statusMessage ?? response.statusCode}';
  }
}
