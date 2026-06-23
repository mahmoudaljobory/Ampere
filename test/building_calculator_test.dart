import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/features/building/domain/building_calculator.dart';

void main() {
  final calc = BuildingCalculator();

  group('BuildingCalculator — توزيع مولدة البناية', () {
    test('شقتان متساويتان = حصص متساوية', () {
      final r = calc.calculate(
        apartments: [('شقة أ', 10.0), ('شقة ب', 10.0)],
        generatorAmps: 25,
        ampPriceMonthly: 12000,
      );
      expect(r.apartments.length, 2);
      expect(r.apartments[0].sharePercent, closeTo(50, 0.1));
      expect(r.apartments[1].sharePercent, closeTo(50, 0.1));
      expect(r.totalLoadAmps, 20);
      expect(r.monthlyGeneratorCost, 25 * 12000);
      expect(r.overload, isFalse);
      expect(r.verdict, contains('عادل'));
    });

    test('حمل أعلى = حصة أكبر', () {
      final r = calc.calculate(
        apartments: [('كبيرة', 15.0), ('صغيرة', 5.0)],
        generatorAmps: 25,
        ampPriceMonthly: 10000,
      );
      expect(r.apartments[0].sharePercent, closeTo(75, 0.1));
      expect(r.apartments[1].sharePercent, closeTo(25, 0.1));
      expect(r.apartments[0].fairShareIqd,
          closeTo(r.monthlyGeneratorCost * 0.75, 1));
    });

    test('حمل يتجاوز المولدة = تحذير', () {
      final r = calc.calculate(
        apartments: [('أ', 20.0), ('ب', 20.0)],
        generatorAmps: 25,
        ampPriceMonthly: 12000,
      );
      expect(r.overload, isTrue);
      expect(r.totalLoadAmps, 40);
      expect(r.verdict, contains('يتجاوز'));
    });

    test('شقة واحدة = 100% حصة', () {
      final r = calc.calculate(
        apartments: [('الوحيدة', 10.0)],
        generatorAmps: 15,
        ampPriceMonthly: 12000,
      );
      expect(r.apartments.length, 1);
      expect(r.apartments[0].sharePercent, closeTo(100, 0.1));
      expect(r.apartments[0].fairShareIqd, r.monthlyGeneratorCost);
    });

    test('حمل صفر لكل الشقق = حصة 0%', () {
      final r = calc.calculate(
        apartments: [('أ', 0.0), ('ب', 0.0)],
        generatorAmps: 25,
        ampPriceMonthly: 12000,
      );
      expect(r.apartments[0].sharePercent, 0);
      expect(r.apartments[0].fairShareIqd, 0);
    });

    test('shareText يحتوي بيانات البناية', () {
      final r = calc.calculate(
        apartments: [('شقة 1', 10.0), ('شقة 2', 5.0)],
        generatorAmps: 20,
        ampPriceMonthly: 12000,
      );
      final text = BuildingCalculator.shareText(r);
      expect(text, contains('شقة 1'));
      expect(text, contains('شقة 2'));
      expect(text, contains('أمبير'));
      expect(text, contains('مولدة'));
    });
  });
}
