import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/features/challenge/domain/summer_challenge.dart';

void main() {
  final challenge = SummerChallenge();

  group('SummerChallenge — تحدي 50 درجة', () {
    test('بيت مثالي = نتيجة عالية وشارة جاهز', () {
      final r = challenge.evaluate(
        totalLoadAmps: 15,
        nationalAmps: 32,
        generatorAmps: 25,
        overGenerator: false,
        nearNationalLimit: false,
        deviceCount: 5,
        monthlyKwh: 300,
        hasCoolingCalc: true,
      );
      expect(r.score, greaterThanOrEqualTo(85));
      expect(r.badge, contains('جاهز'));
      expect(r.ready, isTrue);
      expect(r.checks.where((c) => c.passed).length, greaterThanOrEqualTo(5));
    });

    test('بيت متوسط الجاهزية = بعض الفحوصات تفشل', () {
      final r = challenge.evaluate(
        totalLoadAmps: 18, // ضمن 80% = 20 — فحص الهامش ينجح
        nationalAmps: 32,
        generatorAmps: 25,
        overGenerator: false,
        nearNationalLimit: false,
        deviceCount: 2, // أقل من 3 — فحص يفشل
        monthlyKwh: 30, // أقل من 50 — فحص يفشل
        hasCoolingCalc: false, // فحص يفشل
      );
      // 3 فحوصات تنجح (مولدة + قاطع + هامش)، 3 تفشل = 50%
      expect(r.score, closeTo(50, 1));
      expect(r.score, lessThan(85));
    });

    test('بيت غير جاهز = نتيجة منخفضة', () {
      final r = challenge.evaluate(
        totalLoadAmps: 35,
        nationalAmps: 32,
        generatorAmps: 25,
        overGenerator: true,
        nearNationalLimit: true,
        deviceCount: 1,
        monthlyKwh: 10,
        hasCoolingCalc: false,
      );
      expect(r.score, lessThan(60));
      expect(r.badge, contains('يحتاج'));
      expect(r.ready, isFalse);
    });

    test('الفحوصات الحرجة: المولدة والقاطع', () {
      final r = challenge.evaluate(
        totalLoadAmps: 30,
        nationalAmps: 32,
        generatorAmps: 25,
        overGenerator: true,
        nearNationalLimit: true,
        deviceCount: 5,
        monthlyKwh: 300,
        hasCoolingCalc: true,
      );
      final criticalFailed =
          r.checks.where((c) => c.critical && !c.passed).toList();
      expect(criticalFailed.length, 2);
    });

    test('هامش 20% على المولدة يحتاج 80% حمل', () {
      final r = challenge.evaluate(
        totalLoadAmps: 21, // > 25 * 0.8 = 20
        nationalAmps: 32,
        generatorAmps: 25,
        overGenerator: false,
        nearNationalLimit: false,
        deviceCount: 5,
        monthlyKwh: 300,
        hasCoolingCalc: true,
      );
      final reserveCheck = r.checks.last;
      expect(reserveCheck.passed, isFalse);
    });

    test('رسالة المشاركة تحتوي النتيجة', () {
      final r = challenge.evaluate(
        totalLoadAmps: 10,
        nationalAmps: 32,
        generatorAmps: 25,
        overGenerator: false,
        nearNationalLimit: false,
        deviceCount: 5,
        monthlyKwh: 300,
        hasCoolingCalc: true,
      );
      expect(r.shareMessage, contains('${r.score}'));
      expect(r.shareMessage, contains('تحدي'));
    });

    test('عدد الفحوصات ثابت = 6', () {
      final r = challenge.evaluate(
        totalLoadAmps: 10,
        nationalAmps: 32,
        generatorAmps: 25,
        overGenerator: false,
        nearNationalLimit: false,
        deviceCount: 1,
        monthlyKwh: 10,
        hasCoolingCalc: false,
      );
      expect(r.checks.length, 6);
    });
  });
}
