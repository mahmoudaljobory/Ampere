import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/core/domain/iraqi_electricity_tariff.dart';

void main() {
  group('IraqiElectricityTariff — تغطية موسعة', () {
    test('القطاع التجاري: 500 كواط·س', () {
      final bill = IraqiElectricityTariff.billForKwh(
        500,
        type: IraqiBillingType.commercial,
      );
      expect(bill, closeTo(500 * 60, 1));
    });

    test('القطاع التجاري: 1500 كواط·س يشمل الشريحة الثانية', () {
      final bill = IraqiElectricityTariff.billForKwh(
        1500,
        type: IraqiBillingType.commercial,
      );
      expect(bill, closeTo(1000 * 60 + 500 * 80, 1));
    });

    test('القطاع التجاري: 3000 كواط·س يشمل الشريحة الثالثة', () {
      final bill = IraqiElectricityTariff.billForKwh(
        3000,
        type: IraqiBillingType.commercial,
      );
      expect(bill, closeTo(1000 * 60 + 1000 * 80 + 1000 * 120, 1));
    });

    test('استهلاك سالب = 0', () {
      expect(IraqiElectricityTariff.billForKwh(-100), 0);
    });

    test('استهلاك صفر = 0', () {
      expect(IraqiElectricityTariff.billForKwh(0), 0);
    });

    test('marginalCost إضافية صفرية = 0', () {
      expect(IraqiElectricityTariff.marginalCost(1000, 0), 0);
      expect(IraqiElectricityTariff.marginalCost(1000, -50), 0);
    });

    test('effectiveRate عند صفر = سعر الشريحة الأولى', () {
      final rate = IraqiElectricityTariff.effectiveRate(0);
      expect(rate, 10);
    });

    test('effectiveRate يرتفع مع الاستهلاك', () {
      final low = IraqiElectricityTariff.effectiveRate(500);
      final high = IraqiElectricityTariff.effectiveRate(5000);
      expect(high, greaterThan(low));
    });

    test('effectiveRate تجاري عند صفر = 60', () {
      final rate = IraqiElectricityTariff.effectiveRate(
        0,
        type: IraqiBillingType.commercial,
      );
      expect(rate, 60);
    });

    test('breakdown يعيد قائمة فارغة عند صفر', () {
      expect(IraqiElectricityTariff.breakdown(0), isEmpty);
    });

    test('breakdown يعيد شريحة واحدة ضمن 1500', () {
      final lines = IraqiElectricityTariff.breakdown(1000);
      expect(lines.length, 1);
      expect(lines[0].kwh, 1000);
      expect(lines[0].pricePerKwh, 10);
      expect(lines[0].subtotal, 10000);
    });

    test('breakdown يعيد شريحتين فوق 1500', () {
      final lines = IraqiElectricityTariff.breakdown(2000);
      expect(lines.length, 2);
      expect(lines[0].kwh, 1500);
      expect(lines[1].kwh, 500);
    });

    test('breakdown تجاري', () {
      final lines = IraqiElectricityTariff.breakdown(
        1500,
        type: IraqiBillingType.commercial,
      );
      expect(lines.length, 2);
      expect(lines[0].pricePerKwh, 60);
      expect(lines[1].pricePerKwh, 80);
    });

    test('tiersFor يعيد الشرائح الصحيحة', () {
      expect(
        IraqiElectricityTariff.tiersFor(IraqiBillingType.residential),
        IraqiElectricityTariff.residentialTiers,
      );
      expect(
        IraqiElectricityTariff.tiersFor(IraqiBillingType.commercial),
        IraqiElectricityTariff.commercialTiers,
      );
    });

    test('عدد الشرائح السكنية = 4، التجارية = 3', () {
      expect(IraqiElectricityTariff.residentialTiers.length, 4);
      expect(IraqiElectricityTariff.commercialTiers.length, 3);
    });
  });

  group('IraqiBillingType — التسميات', () {
    test('السكني', () {
      expect(IraqiBillingType.residential.label, contains('سكني'));
    });

    test('التجاري', () {
      expect(IraqiBillingType.commercial.label, contains('تجاري'));
    });
  });
}
