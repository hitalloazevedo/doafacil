import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/utils/initials.dart';
import 'package:doafacil/received/widgets/received_donation_card.dart';

void main() {
  group('initialsOf', () {
    test('returns the first uppercased character', () {
      expect(initialsOf('maria'), 'M');
      expect(initialsOf('  joão'), 'J');
    });

    test('falls back when empty', () {
      expect(initialsOf(''), '?');
      expect(initialsOf('   '), '?');
      expect(initialsOf('', fallback: 'X'), 'X');
    });
  });

  test('formatConfirmationCode inserts a hyphen for 4-char codes', () {
    expect(formatConfirmationCode('M8K2'), 'M8-K2');
    expect(formatConfirmationCode('ABC'), 'ABC');
  });
}
