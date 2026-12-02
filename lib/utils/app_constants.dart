class AppConstants {
  static const String appName = 'IKEE CAKE';

  static const String currency = 'Rp';

  static const int maxImageSize = 5 * 1024 * 1024;

  static String formatRupiah(num value) {
    final int roundedValue = value.round();
    final String number = roundedValue.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < number.length; i++) {
      buffer.write(number[i]);

      final int remaining = number.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }

    return '$currency ${buffer.toString()}';
  }
}
