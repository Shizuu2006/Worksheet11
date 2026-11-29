/// Memformat angka integer ke format mata uang Rupiah, mis. `Rp900.000`.
String formatRupiah(int amount) {
  final isNegative = amount < 0;
  final digits = amount.abs().toString();
  final buffer = StringBuffer();

  for (var i = 0; i < digits.length; i++) {
    final fromRight = digits.length - i;
    if (i > 0 && fromRight % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }

  return isNegative ? '-Rp$buffer' : 'Rp$buffer';
}

