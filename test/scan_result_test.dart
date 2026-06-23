import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/features/scanner/domain/scan_result.dart';

void main() {
  group('ScanResult — نتيجة عين أمبير', () {
    test('إنشاء وتحويل لجهاز', () {
      const sr = ScanResult(name: 'سبلت', watts: 1300, category: 'تبريد');
      final d = sr.toDevice();
      expect(d.name, 'سبلت');
      expect(d.watts, 1300);
      expect(d.category, 'تبريد');
      expect(d.surgeFactor, 3); // يبدو كضاغط
    });

    test('جهاز غير ضاغط = surgeFactor 1.2', () {
      const sr = ScanResult(name: 'شاشة', watts: 120, category: 'ترفيه');
      final d = sr.toDevice();
      expect(d.surgeFactor, 1.2);
    });

    test('اسم يحتوي ماركة', () {
      const sr = ScanResult(
          name: 'مكيف', watts: 1300, brand: 'Gree', category: 'تبريد');
      final d = sr.toDevice();
      expect(d.name, contains('Gree'));
      expect(d.name, contains('مكيف'));
    });

    test('fromJson يحول خريطة لنتيجة', () {
      final sr = ScanResult.fromJson({
        'name': 'ثلاجة',
        'watts': 200,
        'volts': 220,
        'amps': 0.9,
        'category': 'مطبخ',
        'brand': 'Samsung',
        'model': 'RT35',
        'confidence': 0.95,
      });
      expect(sr.name, 'ثلاجة');
      expect(sr.watts, 200);
      expect(sr.volts, 220);
      expect(sr.amps, closeTo(0.9, 0.01));
      expect(sr.brand, 'Samsung');
      expect(sr.model, 'RT35');
      expect(sr.confidence, 0.95);
    });

    test('fromJson يتعامل مع القيم الافتراضية', () {
      final sr = ScanResult.fromJson({'name': 'جهاز', 'watts': 500});
      expect(sr.volts, 220);
      expect(sr.category, 'ممسوح');
      expect(sr.confidence, 1.0);
      expect(sr.brand, isNull);
    });

    test('fromJson بدون اسم = جهاز غير معروف', () {
      final sr = ScanResult.fromJson({'watts': 100});
      expect(sr.name, 'جهاز غير معروف');
    });

    test('كشف ضواغط: ثلاجة ومجمدة ومضخة', () {
      for (final name in ['ثلاجة', 'مجمدة', 'مضخة ماء']) {
        final sr = ScanResult(name: name, watts: 500);
        final d = sr.toDevice();
        expect(d.surgeFactor, 3, reason: '$name should be compressor');
      }
    });

    test('Equatable يقارن بالاسم والواط والفولت والموديل', () {
      const a = ScanResult(name: 'X', watts: 100, volts: 220, model: 'M1');
      const b = ScanResult(name: 'X', watts: 100, volts: 220, model: 'M1');
      expect(a, equals(b));
    });
  });
}
