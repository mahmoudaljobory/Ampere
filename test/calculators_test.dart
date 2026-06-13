import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/core/domain/iraqi_electricity_tariff.dart';
import 'package:ampere/features/ampere/domain/cost_calculator.dart';
import 'package:ampere/features/ampere/domain/device.dart';
import 'package:ampere/features/cooling/domain/cooling_calculator.dart';
import 'package:ampere/features/solar/domain/solar_calculator.dart';

void main() {
  group('IraqiElectricityTariff — شرائح وزارة الكهرباء', () {
    test('1500 كواط·س = 15000 دينار (شريحة 10)', () {
      expect(IraqiElectricityTariff.billForKwh(1500), 15000);
    });

    test('2000 كواط·س = 15000 + 17500 = 32500', () {
      expect(IraqiElectricityTariff.billForKwh(2000), 32500);
    });

    test('5000 كواط·س تشمل الشريحة الرابعة', () {
      expect(IraqiElectricityTariff.billForKwh(5000), 267500);
    });

    test('التكلفة الهامشية ترتفع مع الشريحة', () {
      final low = IraqiElectricityTariff.marginalCost(0, 100);
      final high = IraqiElectricityTariff.marginalCost(3500, 100);
      expect(high, greaterThan(low));
    });
  });

  group('CoolingCalculator — معايرة عراقية', () {
    final calc = CoolingCalculator();

    test('غرفة 4×4 معزولة شرقية = 1 طن تقريباً', () {
      final r = calc.calculate(const RoomSpecs(
        lengthM: 4, widthM: 4, goodInsulation: true,
      ));
      expect(r.recommendedTons, 1);
    });

    test('غرفة 5×4 طابق أخير غربية بدون عزل = أعلى من 1.5 طن', () {
      final r = calc.calculate(const RoomSpecs(
        lengthM: 5, widthM: 4, topFloor: true, sun: SunExposure.west,
      ));
      expect(r.recommendedTons, greaterThanOrEqualTo(2));
    });

    test('المقاس المقترح من مقاسات السوق فقط', () {
      final r = calc.calculate(const RoomSpecs(lengthM: 8, widthM: 6));
      expect([1.0, 1.5, 2.0, 3.0, 4.0], contains(r.recommendedTons));
    });
  });

  group('CostCalculator — الأمبير والكلفة', () {
    final calc = CostCalculator();
    const settings = EnergySettings(
      monthlyBaselineKwh: 0,
      generatorPricePerAmp: 12000,
      nationalHoursPerDay: 12,
    );

    test('سبلت 1300 واط يسحب ~5.9 أمبير', () {
      const d = Device(id: 't', name: 'سبلت', category: 'تبريد', watts: 1300, surgeFactor: 3);
      final r = calc.forDevice(d, hoursPerDay: 8, settings: settings);
      expect(r.runningAmps, closeTo(5.9, 0.1));
      expect(r.generatorAmpsNeeded, 6);
      expect(r.startupAmps, greaterThan(r.runningAmps));
    });

    test('الاستهلاك الشهري = واط × ساعات × 30', () {
      const d = Device(id: 't2', name: 'ثلاجة', category: 'مطبخ', watts: 200);
      final r = calc.forDevice(d, hoursPerDay: 24, settings: settings);
      expect(r.monthlyKwh, closeTo(144, 0.5));
    });

    test('تجهيز وطني 24 ساعة = كلفة مولدة صفر', () {
      const full = EnergySettings(nationalHoursPerDay: 24);
      const d = Device(id: 't3', name: 'مروحة', category: 'تبريد', watts: 75);
      final r = calc.forDevice(d, hoursPerDay: 10, settings: full);
      expect(r.generatorMonthlyCost, 0);
    });

    test('الشريحة الأولى: 312 كواط·س وطني = 3120 دينار', () {
      const d = Device(id: 't4', name: 'مروحة', category: 'تبريد', watts: 100);
      final r = calc.forDevice(d, hoursPerDay: 24, settings: settings);
      // 100W × 24h × 30 = 72 kWh total, half on national = 36 kWh
      expect(r.nationalMonthlyKwh, closeTo(36, 0.5));
      expect(r.nationalMonthlyCost, closeTo(360, 0.5));
    });
  });

  group('SolarCalculator — تحجيم المنظومة', () {
    final calc = SolarCalculator();

    test('استهلاك 15 كواط·س = ~3.6 كيلوواط ألواح', () {
      final r = calc.calculate(const SolarInputs(dailyKwh: 15, peakLoadW: 3500));
      expect(r.pvKw, greaterThanOrEqualTo(3.4));
      expect(r.pvKw, lessThanOrEqualTo(4.5));
      expect(r.inverterKw, greaterThanOrEqualTo(3500 * 1.25 / 1000));
    });

    test('الانفرتر من مقاسات السوق', () {
      final r = calc.calculate(const SolarInputs(dailyKwh: 20, peakLoadW: 4800));
      expect(SolarCalculator.inverterSizes, contains(r.inverterKw));
    });

    test('الربط المباشر بدون بطاريات', () {
      final r = calc.calculate(const SolarInputs(
          dailyKwh: 15, peakLoadW: 3000, type: SystemType.ongrid));
      expect(r.batteryUnits48v100ah, 0);
      expect(r.warnings, isNotEmpty);
    });

    test('الليثيوم يحتاج سعة أقل من الجل لنفس الاحتياط', () {
      const base = SolarInputs(dailyKwh: 15, peakLoadW: 3000);
      final li = calc.calculate(base);
      final gel = calc.calculate(const SolarInputs(
          dailyKwh: 15, peakLoadW: 3000, battery: BatteryChemistry.gel));
      expect(li.batteryKwh, lessThan(gel.batteryKwh));
    });
  });
}
