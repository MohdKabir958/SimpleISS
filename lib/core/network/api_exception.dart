import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;
  final Map<String, dynamic>? details;

  ApiException({
    required this.message,
    this.statusCode,
    this.code,
    this.details,
  });

  factory ApiException.fromDioError(DioException error) {
    if (error.response?.data != null && error.response?.data is Map<String, dynamic>) {
      final data = error.response!.data as Map<String, dynamic>;
      if (data.containsKey('error')) {
        final errObj = data['error'] as Map<String, dynamic>;
        return ApiException(
          message: errObj['message'] ?? 'An unknown error occurred.',
          code: errObj['code'],
          statusCode: errObj['statusCode'] ?? error.response?.statusCode,
          details: errObj['details'],
        );
      }
    }
    
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(message: 'Connection timed out. Please check your internet connection.');
      case DioExceptionType.connectionError:
        return ApiException(message: 'Failed to connect to the server. Please try again later.');
      default:
        return ApiException(message: error.message ?? 'An unexpected error occurred.', statusCode: error.response?.statusCode);
    }
  }

  @override
  String toString() => message;
}
