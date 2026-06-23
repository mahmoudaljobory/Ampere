import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/features/bill/domain/bill_calculator.dart';

void main() {
  final calc = BillCalculator();

  group('BillCalculator — تحليل الفاتورة', () {
    test('استهلاك 1000 كواط·س ضمن الشريحة الأولى', () {
      final r = calc.analyze(previousReading: 0, currentReading: 1000);
      expect(r.consumptionKwh, 1000);
      expect(r.expectedBill, closeTo(10000, 1));
      expect(r.tierLabel, contains('الأولى'));
      expect(r.breakdown, isNotEmpty);
      expect(r.effectiveRate, closeTo(10, 0.5));
      expect(r.actualBill, isNull);
      expect(r.isOvercharged, isNull);
    });

    test('استهلاك 2000 كواط·س يشمل الشريحة الثانية', () {
      final r = calc.analyze(previousReading: 100, currentReading: 2100);
      expect(r.consumptionKwh, 2000);
      expect(r.expectedBill, closeTo(32500, 1));
      expect(r.tierLabel, contains('الثانية'));
    });

    test('استهلاك 3500 كواط·س يشمل الشريحة الثالثة', () {
      final r = calc.analyze(previousReading: 0, currentReading: 3500);
      expect(r.consumptionKwh, 3500);
      expect(r.tierLabel, contains('الثالثة'));
    });

    test('استهلاك 5000 كواط·س يصل الشريحة الرابعة', () {
      final r = calc.analyze(previousReading: 0, currentReading: 5000);
      expect(r.consumptionKwh, 5000);
      expect(r.tierLabel, contains('الرابعة'));
    });

    test('القراءة السالبة تُقبض عند صفر', () {
      final r = calc.analyze(previousReading: 500, currentReading: 300);
      expect(r.consumptionKwh, 0);
      expect(r.expectedBill, 0);
    });

    test('فاتورة فعلية أعلى بكثير = مبالغ فيها', () {
      final r = calc.analyze(
        previousReading: 0,
        currentReading: 1000,
        actualBillPaid: 20000,
      );
      expect(r.actualBill, 20000);
      expect(r.difference, closeTo(10000, 1));
      expect(r.isOvercharged, isTrue);
      expect(r.verdict, contains('أعلى'));
    });

    test('فاتورة فعلية أقل = صفقة جيدة', () {
      final r = calc.analyze(
        previousReading: 0,
        currentReading: 1000,
        actualBillPaid: 5000,
      );
      expect(r.isOvercharged, isFalse);
      expect(r.verdict, contains('أقل'));
    });

    test('فاتورة فعلية قريبة = ضمن النطاق', () {
      final r = calc.analyze(
        previousReading: 0,
        currentReading: 1000,
        actualBillPaid: 10500,
      );
      expect(r.isOvercharged, isFalse);
      expect(r.verdict, contains('ضمن'));
    });

    test('تقدير الشهر القادم أعلى بـ 10%', () {
      final r = calc.analyze(previousReading: 0, currentReading: 1000);
      expect(r.nextMonthEstimate, isNotNull);
      expect(r.nextMonthEstimate!, greaterThan(r.expectedBill));
    });

    test('بدون فاتورة فعلية = حكم وصفي فقط', () {
      final r = calc.analyze(previousReading: 0, currentReading: 1000);
      expect(r.verdict, contains('المتوقعة'));
    });
  });
}
