import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/utils/money.dart';

void main() {
  group('parseAmountToCents', () {
    test('parses whole and decimal amounts', () {
      expect(parseAmountToCents('10'), 1000);
      expect(parseAmountToCents('25,5'), 2550);
      expect(parseAmountToCents('1234.50'), 123450);
      expect(parseAmountToCents('0,05'), 5);
      expect(parseAmountToCents('7,'), 700);
    });

    test('returns null for empty or malformed input', () {
      expect(parseAmountToCents(''), isNull);
      expect(parseAmountToCents(' '), isNull);
      expect(parseAmountToCents(','), isNull);
      expect(parseAmountToCents('abc'), isNull);
      expect(parseAmountToCents('1,234'), isNull);
    });
  });

  test('formatCents renders reais with two decimals', () {
    expect(formatCents(1000), 'R\$ 10,00');
    expect(formatCents(2550), 'R\$ 25,50');
    expect(formatCents(5), 'R\$ 0,05');
    expect(formatCents(425000), 'R\$ 4.250,00');
  });
}
