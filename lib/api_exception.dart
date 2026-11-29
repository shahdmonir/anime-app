
import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException(
          'Connection timed out. Please try again.',
        );

      case DioExceptionType.sendTimeout:
        return const ApiException(
          'Sending the request took too long.',
        );

      case DioExceptionType.receiveTimeout:
        return const ApiException(
          'The server took too long to respond.',
        );

      case DioExceptionType.transformTimeout:
        return const ApiException(
          'Processing the response took too long.',
        );

      case DioExceptionType.connectionError:
        return const ApiException(
          'No internet connection.',
        );

      case DioExceptionType.cancel:
        return const ApiException(
          'Request was cancelled.',
        );

      case DioExceptionType.badCertificate:
        return const ApiException(
          'Secure connection failed.',
        );

      case DioExceptionType.badResponse:
        return ApiException._fromResponse(e.response);

      case DioExceptionType.unknown:
        return const ApiException(
          'Something went wrong. Please try again.',
        );
    }
  }

  factory ApiException._fromResponse(Response? response) {
    final code = response?.statusCode;
    final data = response?.data;

    // First, try to read the API's own error message.
    if (data is Map) {
      final errors = data['errors'];

      if (errors is List && errors.isNotEmpty) {
        final firstError = errors.first;

        if (firstError is Map) {
          final detail = firstError['detail'];

          if (detail is String && detail.trim().isNotEmpty) {
            return ApiException(
              detail,
              statusCode: code,
            );
          }
        }
      }
    }

    // If the API did not provide a detail, use a fallback.
    switch (code) {
      case 400:
        return ApiException(
          'Bad request. Please check your request parameters.',
          statusCode: code,
        );

      case 406:
        return ApiException(
          'Not acceptable. The server cannot provide the requested response.',
          statusCode: code,
        );

      case 401:
        return ApiException(
          'Unauthorized. Please log in again.',
          statusCode: code,
        );

      case 403:
        return ApiException(
          "You don't have permission to do this.",
          statusCode: code,
        );

      case 404:
        return ApiException(
          'Requested data was not found.',
          statusCode: code,
        );

      case 408:
        return ApiException(
          'Request timed out.',
          statusCode: code,
        );

      case 429:
        return ApiException(
          'Too many requests. Please try again later.',
          statusCode: code,
        );

      case 500:
      case 502:
      case 503:
      case 504:
        return ApiException(
          'Server error. Please try again later.',
          statusCode: code,
        );

      default:
        return ApiException(
          'Unexpected error (${code ?? "unknown"}).',
          statusCode: code,
        );
    }
  }

  @override
  String toString() => message;
}
