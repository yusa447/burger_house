String formatPrice(num value) {
  final hasDecimals = value % 1 != 0;
  return '₺${value.toStringAsFixed(hasDecimals ? 2 : 0)}';
}

String formatDateTime(DateTime value) {
  String twoDigits(int number) => number.toString().padLeft(2, '0');
  return '${twoDigits(value.day)}.${twoDigits(value.month)}.${value.year} '
      '${twoDigits(value.hour)}:${twoDigits(value.minute)}';
}
