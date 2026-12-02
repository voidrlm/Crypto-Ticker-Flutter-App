/// Number formatting helpers. Kept dependency-free on purpose.
class Fmt {
  Fmt._();

  /// Formats a USD price with precision that adapts to its magnitude, e.g.
  /// `$64,210.55`, `$0.4512`, `$0.00001234`.
  static String price(double? value) {
    if (value == null) return '—';
    final abs = value.abs();
    int decimals;
    if (abs >= 1) {
      decimals = 2;
    } else if (abs >= 0.01) {
      decimals = 4;
    } else if (abs == 0) {
      decimals = 2;
    } else {
      decimals = 8;
    }
    final sign = value < 0 ? '-' : '';
    return '$sign\$${_group(abs.toStringAsFixed(decimals))}';
  }

  /// Formats large USD amounts compactly, e.g. `$1.27T`, `$34.5B`.
  static String compactUsd(double? value) {
    if (value == null) return '—';
    return '\$${compact(value)}';
  }

  /// Formats a large number compactly, e.g. `19.7M`.
  static String compact(double? value) {
    if (value == null) return '—';
    final abs = value.abs();
    final sign = value < 0 ? '-' : '';
    const units = [(1e12, 'T'), (1e9, 'B'), (1e6, 'M'), (1e3, 'K')];
    for (final (threshold, suffix) in units) {
      if (abs >= threshold) {
        return '$sign${(abs / threshold).toStringAsFixed(2)}$suffix';
      }
    }
    return '$sign${abs.toStringAsFixed(abs >= 100 ? 0 : 2)}';
  }

  /// Formats a percentage with an explicit sign, e.g. `+2.31%`, `-0.84%`.
  static String percent(double? value) {
    if (value == null) return '—';
    final sign = value >= 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}%';
  }

  /// Formats a time of day as `HH:mm`.
  static String time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static String _group(String fixed) {
    final parts = fixed.split('.');
    final whole = parts[0];
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
      buffer.write(whole[i]);
    }
    if (parts.length > 1) buffer.write('.${parts[1]}');
    return buffer.toString();
  }
}
