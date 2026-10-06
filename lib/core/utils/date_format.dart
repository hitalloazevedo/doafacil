/// Formats [date] as dd/MM/yyyy.
String formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

const _monthNames = [
  'Janeiro',
  'Fevereiro',
  'Março',
  'Abril',
  'Maio',
  'Junho',
  'Julho',
  'Agosto',
  'Setembro',
  'Outubro',
  'Novembro',
  'Dezembro',
];

/// Formats [date] as "24 de Outubro, 2023".
String formatLongDate(DateTime date) {
  return '${date.day} de ${_monthNames[date.month - 1]}, ${date.year}';
}
