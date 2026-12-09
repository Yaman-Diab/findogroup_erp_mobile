import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/error/failure_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('status mapping retains validation errors and the server code', () {
    final validation = FailureMapper.fromStatus(
      422,
      fieldErrors: {'title': 'required'},
    );
    expect(
      validation,
      isA<Validation>().having(
        (failure) => failure.fieldErrors,
        'fieldErrors',
        {'title': 'required'},
      ),
    );
    expect(FailureMapper.fromStatus(403), isA<Forbidden>());
    expect(FailureMapper.fromStatus(409), isA<Conflict>());
    expect(
      FailureMapper.fromStatus(503),
      isA<Server>().having((failure) => failure.statusCode, 'statusCode', 503),
    );
  });
}
