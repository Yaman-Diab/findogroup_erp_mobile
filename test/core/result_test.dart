import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/result/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('guard returns a value from sync and async operations', () async {
    expect(
      await guard(() => 1),
      isA<Ok<int>>().having((ok) => ok.value, 'value', 1),
    );
    expect(await guard(() async => 'ready'), isA<Ok<String>>());
  });

  test('guard retains the cause and stack trace of an exception', () async {
    final exception = FormatException('Invalid fixture');
    final result = await guard<void>(() async => throw exception);

    expect(
      result,
      isA<Err<void>>().having(
        (err) => err.failure,
        'failure',
        isA<UnexpectedFailure>()
            .having((failure) => failure.cause, 'cause', same(exception))
            .having(
              (failure) => failure.stackTrace.toString(),
              'stack trace',
              isNotEmpty,
            ),
      ),
    );
  });
}
