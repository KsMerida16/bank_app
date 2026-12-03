import 'package:bank_app/core/errors/error_mapper.dart';
import 'package:bank_app/core/errors/failures.dart';
import 'package:bank_app/features/transfers/data/data_sources/transfers_data_source.dart';
import 'package:dio/dio.dart';

typedef TokenProvider = Future<String?> Function();

class TransfersApiDataSource implements TransfersDataSource {
  const TransfersApiDataSource({
    required this.dio,
    required this.tokenProvider,
  });

  final Dio dio;
  final TokenProvider tokenProvider;

  @override
  Future<Map<String, dynamic>> transferFunds({
    required String fromAccountNumber,
    required String toAccountNumber,
    required double amount,
    required String note,
    String? operationId,
  }) async {
    final token = await tokenProvider();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('Tu sesión expiró. Inicia sesión de nuevo.');
    }
    try {
      final response = await dio.post<dynamic>(
        '/transfers',
        data: {
          'fromAccountNumber': fromAccountNumber,
          'toAccountNumber': toAccountNumber,
          'amount': double.parse(amount.toStringAsFixed(2)),
          'note': note,
          'operationId': ?operationId,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (e) {
      throw _toFailure(e);
    }
  }

  Failure _toFailure(DioException e) {
    final status = e.response?.statusCode;
    final body = e.response?.data;
    final error = body is Map ? body['error'] : null;
    if (error is Map) {
      final message =
          error['message']?.toString() ??
          'No se pudo completar la transferencia.';
      final reason = error['reason']?.toString();
      switch (status) {
        case 400:
        case 409:
          return ValidationFailure(message, cause: e, reason: reason);
        case 403:
          return PermissionFailure(message, cause: e, reason: reason);
        case 404:
          return NotFoundFailure(message, cause: e, reason: reason);
      }
    }
    return mapToFailure(e);
  }
}
