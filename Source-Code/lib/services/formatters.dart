/// Compact INR Lakhs Per Annum (₹L) formatting used across the app.
class Formatters {
  const Formatters._();

  static String lpa(double value) {
    final abs = value.abs();
    final digits = abs >= 100 ? 1 : 2;
    final text = value.toStringAsFixed(digits);
    return '₹${_stripZeros(text)}L';
  }

  static String lpaFull(double value) {
    final text = value.toStringAsFixed(2);
    return '₹${_stripZeros(text)} LPA';
  }

  static String signedLpa(double value) {
    final sign = value < 0 ? '−' : '+';
    return '$sign${lpa(value.abs())}';
  }

  static String percent(double value, {int digits = 0}) {
    final text = value.toStringAsFixed(digits);
    return '${value < 0 ? '−' : ''}${_stripZeros(text)}%';
  }

  static String signedPercent(double value) {
    final sign = value < 0 ? '−' : '+';
    return '$sign${percent(value.abs())}';
  }

  static String percentile(double value) {
    if (value >= 99.5) return '99th';
    final rounded = value.round();
    final suffix = _ordinalSuffix(rounded);
    return '$rounded$suffix';
  }

  static String _stripZeros(String text) {
    if (!text.contains('.')) return text;
    return text.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static String _ordinalSuffix(int n) {
    if (n % 100 >= 11 && n % 100 <= 13) return 'th';
    switch (n % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }
}
