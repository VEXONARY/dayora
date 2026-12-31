import 'package:dayora/core/domain/result/app_failure.dart';
import 'package:dayora/core/domain/result/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Result', () {
    test('Success exposes value and maps', () {
      const result = Success<int, AppFailure>(2);

      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.valueOrNull, 2);
      expect(result.failureOrNull, isNull);

      final mapped = result.map((v) => v * 3);
      expect(mapped, isA<Success<int, AppFailure>>());
      expect(mapped.valueOrNull, 6);
    });

    test('FailureResult exposes failure and preserves it on map', () {
      const failure = ValidationFailure('bad input');
      const result = FailureResult<int, AppFailure>(failure);

      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.failureOrNull, same(failure));

      final mapped = result.map((v) => v * 3);
      expect(mapped, isA<FailureResult<int, AppFailure>>());
      expect(mapped.failureOrNull, same(failure));
    });

    test('when folds both branches', () {
      const ok = Success<String, AppFailure>('ok');
      const err = FailureResult<String, AppFailure>(NotFoundFailure('missing'));

      final okValue = ok.when(success: (v) => 'v:$v', failure: (f) => 'e:$f');
      final errValue = err.when(success: (v) => 'v:$v', failure: (f) => 'e:${f.message}');

      expect(okValue, 'v:ok');
      expect(errValue, 'e:missing');
    });

    test('AppFailure sealed subtypes are distinguishable', () {
      const failures = <AppFailure>[
        ValidationFailure('v'),
        NotFoundFailure('n'),
        ConflictFailure('c'),
        PermissionFailure('p'),
        StorageFailure('s'),
        NetworkFailure('net'),
        AuthFailure('a'),
      ];

      expect(failures.whereType<ValidationFailure>(), hasLength(1));
      expect(failures.whereType<NotFoundFailure>(), hasLength(1));
      expect(failures.whereType<ConflictFailure>(), hasLength(1));
      expect(failures.whereType<PermissionFailure>(), hasLength(1));
      expect(failures.whereType<StorageFailure>(), hasLength(1));
      expect(failures.whereType<NetworkFailure>(), hasLength(1));
      expect(failures.whereType<AuthFailure>(), hasLength(1));
      expect(failures.first.toString(), contains('ValidationFailure'));
    });
  });
}
