import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/utils/validators.dart';

void main() {
  group('AppValidators.email', () {
    test('rejects null', () {
      expect(AppValidators.email(null), 'Informe seu e-mail');
    });

    test('rejects empty and whitespace-only values', () {
      expect(AppValidators.email(''), 'Informe seu e-mail');
      expect(AppValidators.email('   '), 'Informe seu e-mail');
    });

    test('rejects values without an @', () {
      expect(AppValidators.email('not-an-email'), 'E-mail inválido');
    });

    test('accepts a value containing @', () {
      expect(AppValidators.email('user@example.com'), isNull);
    });
  });

  group('AppValidators.requiredField', () {
    test('rejects null and empty values with the given message', () {
      expect(AppValidators.requiredField(null, 'obrigatório'), 'obrigatório');
      expect(AppValidators.requiredField('', 'obrigatório'), 'obrigatório');
    });

    test('rejects whitespace-only values with the given message', () {
      expect(AppValidators.requiredField('   ', 'obrigatório'), 'obrigatório');
    });

    test('accepts any non-empty value', () {
      expect(AppValidators.requiredField('x', 'obrigatório'), isNull);
    });
  });
}
