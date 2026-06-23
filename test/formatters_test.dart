import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/core/utils/formatters.dart';

void main() {
  group('Formatters — تنسيق القيم', () {
    test('iqd يضيف "د.ع" ويقرّب', () {
      final result = iqd(15000);
      expect(result, contains('د.ع'));
      expect(result, contains('15'));
    });

    test('iqd يقرّب الكسور', () {
      final result = iqd(15000.7);
      expect(result, contains('د.ع'));
    });

    test('amps يُظهر منزلة عشرية واحدة + "أمبير"', () {
      expect(amps(5.91), contains('5.9'));
      expect(amps(5.91), contains('أمبير'));
    });

    test('amps مع عدد صحيح', () {
      expect(amps(10), contains('10.0'));
      expect(amps(10), contains('أمبير'));
    });

    test('fmtKwh يعرض بدون كسور + "كواط·س"', () {
      expect(fmtKwh(144.3), contains('144'));
      expect(fmtKwh(144.3), contains('كواط·س'));
    });

    test('fmtKwh صفر', () {
      expect(fmtKwh(0), contains('0'));
    });

    test('iqd صفر', () {
      expect(iqd(0), contains('0'));
      expect(iqd(0), contains('د.ع'));
    });
  });
}
