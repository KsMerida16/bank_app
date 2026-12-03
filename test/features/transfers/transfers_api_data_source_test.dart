import 'dart:convert';
import 'dart:typed_data';

import 'package:bank_app/core/errors/failures.dart';
import 'package:bank_app/features/transfers/data/data_sources/transfers_api_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.status, this.body);

  final int status;
  final Map<String, dynamic> body;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

TransfersApiDataSource _source(_FakeAdapter adapter, {String? token = 'jwt'}) {
  final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
    ..httpClientAdapter = adapter;
  return TransfersApiDataSource(dio: dio, tokenProvider: () async => token);
}

Future<Map<String, dynamic>> _call(TransfersApiDataSource source) =>
    source.transferFunds(
      fromAccountNumber: '10000001111',
      toAccountNumber: '10100001112',
      amount: 150.5,
      note: 'renta',
      operationId: 'operacion-123456789',
    );

void main() {
  test('envía el JWT y el cuerpo esperado a POST /transfers', () async {
    final adapter = _FakeAdapter(201, {
      'ok': true,
      'newBalance': 849.5,
      'reference': 'r1',
      'fee': 0,
    });

    final data = await _call(_source(adapter));

    expect(data['newBalance'], 849.5);
    expect(adapter.last!.path, '/transfers');
    expect(adapter.last!.headers['Authorization'], 'Bearer jwt');
    final sent = adapter.last!.data as Map;
    expect(sent['fromAccountNumber'], '10000001111');
    expect(sent['toAccountNumber'], '10100001112');
    expect(sent['amount'], 150.5);
    expect(sent['operationId'], 'operacion-123456789');
  });

  test('sin sesión lanza AuthFailure y no llama a la API', () async {
    final adapter = _FakeAdapter(201, {});

    await expectLater(
      _call(_source(adapter, token: null)),
      throwsA(isA<AuthFailure>()),
    );
    expect(adapter.last, isNull);
  });

  test('400 de negocio se traduce a ValidationFailure con su motivo', () async {
    final adapter = _FakeAdapter(400, {
      'error': {
        'message': 'Saldo insuficiente.',
        'reason': 'insufficient_funds',
      },
    });

    await expectLater(
      _call(_source(adapter)),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.reason,
          'reason',
          'insufficient_funds',
        ),
      ),
    );
  });

  test('403 se traduce a PermissionFailure', () async {
    final adapter = _FakeAdapter(403, {
      'error': {
        'message': 'La cuenta de origen no es tuya.',
        'reason': 'not_owner',
      },
    });

    await expectLater(
      _call(_source(adapter)),
      throwsA(isA<PermissionFailure>()),
    );
  });

  test('401 sin cuerpo de negocio se traduce a PermissionFailure', () async {
    final adapter = _FakeAdapter(401, {});

    await expectLater(
      _call(_source(adapter)),
      throwsA(isA<PermissionFailure>()),
    );
  });
}
