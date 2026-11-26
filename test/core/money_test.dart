import 'package:expense_tracker/core/money/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money.format', () {
    test('uses Indian digit grouping and hides zero paise', () {
      expect(Money.format(8630000), '₹ 86,300');
      expect(Money.format(11200000), '₹ 1,12,000');
      expect(Money.format(0), '₹ 0');
    });

    test('shows paise when present or forced', () {
      expect(Money.format(124050), '₹ 1,240.50');
      expect(Money.format(124000, forceDecimals: true), '₹ 1,240.00');
    });

    test('signs', () {
      expect(Money.format(-124000), '- ₹ 1,240');
      expect(Money.format(450000, showSign: true), '+ ₹ 4,500');
      expect(Money.format(0, showSign: true), '₹ 0');
    });
  });

  group('Money.parse', () {
    test('accepts common input styles', () {
      expect(Money.parse('1240'), 124000);
      expect(Money.parse('1,240'), 124000);
      expect(Money.parse('₹ 1,240.50'), 124050);
      expect(Money.parse('1240.5'), 124050);
      expect(Money.parse(' 0.99 '), 99);
    });

    test('rejects invalid input', () {
      for (final input in ['', 'abc', '12.345', '-5', '1.2.3', '12.']) {
        expect(Money.parse(input), isNull, reason: input);
      }
    });
  });
}
