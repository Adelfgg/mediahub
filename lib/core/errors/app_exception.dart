import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

/// Typed application error used across repositories so the UI can show
/// a friendly message instead of a raw exception.
sealed class AppException implements Exception {
  const AppException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message${cause == null ? '' : ' ($cause)'}';

  /// Converts any thrown object into an [AppException].
  static AppException from(Object error) {
    if (error is AppException) return error;
    if (error is DioException) {
      return switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.sendTimeout =>
          NetworkException('Connection timed out', error),
        DioExceptionType.badResponse =>
          NetworkException('Server responded with ${error.response?.statusCode}', error),
        DioExceptionType.cancel => const CancelledException(),
        _ => NetworkException(error.message ?? 'Network error', error),
      };
    }
    if (error is PlatformException) {
      if (error.code == 'cancelled') return const CancelledException();
      return NativeException(error.message ?? error.code, error);
    }
    if (error is FormatException) return ParseException(error.message, error);
    return UnknownException(error.toString(), error);
  }
}

final class NetworkException extends AppException {
  const NetworkException(super.message, [super.cause]);
}

final class PermissionException extends AppException {
  const PermissionException(super.message, [super.cause]);
}

final class ParseException extends AppException {
  const ParseException(super.message, [super.cause]);
}

final class NativeException extends AppException {
  const NativeException(super.message, [super.cause]);
}

final class StorageException extends AppException {
  const StorageException(super.message, [super.cause]);
}

final class CancelledException extends AppException {
  const CancelledException() : super('Cancelled');
}

final class UnknownException extends AppException {
  const UnknownException(super.message, [super.cause]);
}
