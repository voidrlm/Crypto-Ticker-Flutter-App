import 'package:crypto_ticker_app/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Fmt.price', () {
    test('groups thousands with 2 decimals', () {
      expect(Fmt.price(64210.554), r'$64,210.55');
      expect(Fmt.price(1234567.8), r'$1,234,567.80');
    });
    test('uses more precision for small values', () {
      expect(Fmt.price(0.45123), r'$0.4512');
      expect(Fmt.price(0.0000123456), r'$0.00001235');
    });
    test('handles null, zero and negatives', () {
      expect(Fmt.price(null), '—');
      expect(Fmt.price(0), r'$0.00');
      expect(Fmt.price(-1520.5), r'-$1,520.50');
    });
  });

  test('Fmt.compactUsd', () {
    expect(Fmt.compactUsd(1.27e12), r'$1.27T');
    expect(Fmt.compactUsd(34.5e9), r'$34.50B');
    expect(Fmt.compactUsd(19.7e6), r'$19.70M');
    expect(Fmt.compactUsd(950), r'$950');
  });

  test('Fmt.percent', () {
    expect(Fmt.percent(2.314), '+2.31%');
    expect(Fmt.percent(-0.845), '-0.84%');
    expect(Fmt.percent(null), '—');
  });
}
