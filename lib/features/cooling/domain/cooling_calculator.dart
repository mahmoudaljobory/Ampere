/// خوارزمية حاسبة التبريد — معايرة على صيف العراق الخمسيني.
///
/// المرجعية: الأساس 650 BTU لكل متر مربع (بدل 500-550 العالمية)
/// بسبب حرارة تتجاوز 50° وعزل ضعيف في أغلب الأبنية.
library;

import 'package:equatable/equatable.dart';

enum SunExposure { north, east, south, west }

class RoomSpecs extends Equatable {
  const RoomSpecs({
    required this.lengthM,
    required this.widthM,
    this.heightM = 3.0,
    this.topFloor = false,
    this.sun = SunExposure.east,
    this.goodInsulation = false,
    this.occupants = 2,
    this.kitchenOrShop = false,
  });

  final double lengthM;
  final double widthM;
  final double heightM;
  final bool topFloor; // الطابق الأخير / سقف مكشوف للشمس
  final SunExposure sun;
  final bool goodInsulation; // عزل ثانوي أو سقف معزول
  final int occupants;
  final bool kitchenOrShop; // مطبخ أو محل (أحمال حرارية إضافية)

  double get areaM2 => lengthM * widthM;

  @override
  List<Object?> get props =>
      [lengthM, widthM, heightM, topFloor, sun, goodInsulation, occupants, kitchenOrShop];
}

class CoolingResult extends Equatable {
  const CoolingResult({
    required this.btu,
    required this.exactTons,
    required this.recommendedTons,
    required this.breakdown,
    required this.estimatedAmps,
    required this.estimatedAmpsInverter,
  });

  final double btu;
  final double exactTons;
  final double recommendedTons; // مقاس السوق العراقي
  final List<String> breakdown; // شرح الحسبة للمستخدم (شفافية = ثقة)
  final double estimatedAmps; // سحب تقريبي لسبلت عادي بهذا المقاس
  final double estimatedAmpsInverter;

  @override
  List<Object?> get props => [btu, exactTons, recommendedTons];
}

class CoolingCalculator {
  static const double _basePerM2 = 650; // أساس عراقي
  static const List<double> _marketSizes = [1, 1.5, 2, 3, 4];

  CoolingResult calculate(RoomSpecs r) {
    final breakdown = <String>[];
    double btu = r.areaM2 * _basePerM2;
    breakdown.add(
        'المساحة ${r.areaM2.toStringAsFixed(1)} م² × 650 وحدة = ${btu.round()} BTU');

    if (r.heightM > 3.2) {
      btu *= 1.10;
      breakdown.add('سقف مرتفع (+10%)');
    }
    if (r.topFloor) {
      btu *= 1.15;
      breakdown.add('طابق أخير مكشوف للشمس (+15%)');
    }
    if (r.sun == SunExposure.west || r.sun == SunExposure.south) {
      btu *= 1.10;
      breakdown.add('واجهة غربية/جنوبية (+10%)');
    }
    if (!r.goodInsulation) {
      btu *= 1.10;
      breakdown.add('بدون عزل ثانوي (+10%)');
    } else {
      breakdown.add('سقف معزول — بدون إضافة');
    }
    if (r.occupants > 2) {
      final extra = (r.occupants - 2) * 600.0;
      btu += extra;
      breakdown.add('${r.occupants - 2} أشخاص إضافيون (+${extra.round()} BTU)');
    }
    if (r.kitchenOrShop) {
      btu += 4000;
      breakdown.add('مطبخ/محل: أحمال حرارية (+4000 BTU)');
    }

    final exactTons = btu / 12000;
    final recommended = _marketSizes.firstWhere(
      (s) => s >= exactTons,
      orElse: () => _marketSizes.last,
    );

    // سحب تقريبي بالأمبير على 220 فولت (سبلت عادي ≈ 1.3 كواط/طن، انفرتر ≈ 0.95)
    final amps = (recommended * 1300) / 220;
    final ampsInv = (recommended * 950) / 220;

    return CoolingResult(
      btu: btu,
      exactTons: exactTons,
      recommendedTons: recommended,
      breakdown: breakdown,
      estimatedAmps: amps,
      estimatedAmpsInverter: ampsInv,
    );
  }
}
