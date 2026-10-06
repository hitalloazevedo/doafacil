/// Parses user input such as "25", "25,5" or "1234.50" into cents. Returns
/// null for empty or malformed input.
int? parseAmountToCents(String input) {
  final match = RegExp(r'^(\d+)(?:[,.](\d{0,2}))?$').firstMatch(input.trim());
  if (match == null) return null;

  final reais = int.parse(match.group(1)!);
  final centsText = (match.group(2) ?? '').padRight(2, '0');
  return reais * 100 + int.parse(centsText);
}

/// Formats cents as "R$ 10,00" (with thousands separators: "R$ 4.250,00").
String formatCents(int cents) {
  final reais = cents ~/ 100;
  final rest = (cents % 100).toString().padLeft(2, '0');
  final digits = reais.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final fromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write('.');
  }
  return 'R\$ $buffer,$rest';
}
