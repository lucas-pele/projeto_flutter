/// Formata valores em reais: 1500 -> "R$ 1.500,00".
String brl(double value) {
  final negative = value < 0;
  final cents = (value.abs() * 100).round();
  final reais = cents ~/ 100;
  final centavos = (cents % 100).toString().padLeft(2, '0');

  final digits = reais.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final fromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write('.');
  }
  return '${negative ? '- ' : ''}R\$ ${buffer.toString()},$centavos';
}

const _meses = ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'];

/// 30/11/2026 -> "30 Nov, 2026"
String shortDate(DateTime d) => '${d.day} ${_meses[d.month - 1]}, ${d.year}';
