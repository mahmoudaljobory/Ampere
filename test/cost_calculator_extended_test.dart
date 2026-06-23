import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/core/domain/iraqi_electricity_tariff.dart';
import 'package:ampere/features/ampere/domain/cost_calculator.dart';
import 'package:ampere/features/ampere/domain/device.dart';

void main() {
  group('EnergySettings — إعدادات الطاقة', () {
    test('nationalShare = hours / 24', () {
      const s = EnergySettings(nationalHoursPerDay: 12);
      expect(s.nationalShare, 0.5);
      expect(s.generatorShare, 0.5);
    });

    test('nationalShare تُقبض بين 0 و 1', () {
      const over = EnergySettings(nationalHoursPerDay: 30);
      expect(over.nationalShare, 1.0);
      expect(over.generatorShare, 0.0);

      const neg = EnergySettings(nationalHoursPerDay: -5);
      expect(neg.nationalShare, 0.0);
      expect(neg.generatorShare, 1.0);
    });

    test('القيم الافتراضية', () {
      const s = EnergySettings();
      expect(s.monthlyBaselineKwh, 0);
      expect(s.generatorPricePerAmp, 12000);
      expect(s.nationalHoursPerDay, 12);
      expect(s.billingType, IraqiBillingType.residential);
    });

    test('Equatable', () {
      const a = EnergySettings(nationalHoursPerDay: 12);
      const b = EnergySettings(nationalHoursPerDay: 12);
      const c = EnergySettings(nationalHoursPerDay: 18);
      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });
  });

  group('CostCalculator.householdNationalBill — فاتورة البيت', () {
    test('بيت 500 كواط·س مع 12 ساعة وطني', () {
      const settings = EnergySettings(nationalHoursPerDay: 12);
      final bill = CostCalculator.householdNationalBill(
        totalMonthlyKwh: 500,
        settings: settings,
      );
      // 500 * 0.5 = 250 kWh national
      expect(bill, closeTo(IraqiElectricityTariff.billForKwh(250), 0.1));
    });

    test('24 ساعة وطني = الفاتورة الكاملة', () {
      const settings = EnergySettings(nationalHoursPerDay: 24);
      final bill = CostCalculator.householdNationalBill(
        totalMonthlyKwh: 1000,
        settings: settings,
      );
      expect(bill, closeTo(IraqiElectricityTariff.billForKwh(1000), 0.1));
    });

    test('تجاري يستخدم شرائح تجارية', () {
      const settings = EnergySettings(
        nationalHoursPerDay: 24,
        billingType: IraqiBillingType.commercial,
      );
      final bill = CostCalculator.householdNationalBill(
        totalMonthlyKwh: 1000,
        settings: settings,
      );
      expect(
        bill,
        closeTo(
          IraqiElectricityTariff.billForKwh(
            1000,
            type: IraqiBillingType.commercial,
          ),
          0.1,
        ),
      );
    });
  });

  group('DeviceCostResult — النتائج', () {
    test('totalMonthlyCost = national + generator', () {
      final calc = CostCalculator();
      const d = Device(id: 't', name: 'A', category: 'C', watts: 1000);
      const s = EnergySettings(nationalHoursPerDay: 12);
      final r = calc.forDevice(d, hoursPerDay: 8, settings: s);
      expect(r.totalMonthlyCost,
          closeTo(r.nationalMonthlyCost + r.generatorMonthlyCost, 0.1));
    });
  });
}
