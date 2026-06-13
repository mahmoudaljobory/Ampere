/// تعرفة الجباية الكهربائية العراقية — القطاع السكني.
///
/// وفق قرار وزارة الكهرباء (آخر تحديث موسّع 2016، ومؤكد ثباته 2025–2026):
/// نظام شرائح تصاعدي شهري بالدينار لكل كيلوواط·ساعة.
class IraqiElectricityTariff {
  IraqiElectricityTariff._();

  /// شرائح الاستهلاك المنزلي — مصدر: وزارة الكهرباء / الجباية الوطنية.
  static const residentialTiers = <TariffTier>[
    TariffTier(
      fromKwh: 1,
      toKwh: 1500,
      pricePerKwh: 10,
      label: 'الشريحة الأولى (1–1500)',
    ),
    TariffTier(
      fromKwh: 1501,
      toKwh: 3000,
      pricePerKwh: 35,
      label: 'الشريحة الثانية (1501–3000)',
    ),
    TariffTier(
      fromKwh: 3001,
      toKwh: 4000,
      pricePerKwh: 80,
      label: 'الشريحة الثالثة (3001–4000)',
    ),
    TariffTier(
      fromKwh: 4001,
      toKwh: null,
      pricePerKwh: 120,
      label: 'الشريحة الرابعة (أكثر من 4000)',
    ),
  ];

  /// شرائح القطاع التجاري — سعر ثابت لكل ألف كيلوواط·ساعة.
  static const commercialTiers = <TariffTier>[
    TariffTier(
      fromKwh: 1,
      toKwh: 1000,
      pricePerKwh: 60,
      label: 'الألف الأول (تجاري)',
    ),
    TariffTier(
      fromKwh: 1001,
      toKwh: 2000,
      pricePerKwh: 80,
      label: 'الألف الثاني (تجاري)',
    ),
    TariffTier(
      fromKwh: 2001,
      toKwh: null,
      pricePerKwh: 120,
      label: 'ما فوق 2000 (تجاري)',
    ),
  ];

  static List<TariffTier> tiersFor(IraqiBillingType type) => switch (type) {
        IraqiBillingType.residential => residentialTiers,
        IraqiBillingType.commercial => commercialTiers,
      };

  /// فاتورة شهرية كاملة لاستهلاك [monthlyKwh] كيلوواط·ساعة.
  static double billForKwh(
    double monthlyKwh, {
    IraqiBillingType type = IraqiBillingType.residential,
  }) {
    if (monthlyKwh <= 0) return 0;
    final tiers = tiersFor(type);
    var remaining = monthlyKwh;
    var total = 0.0;
    var cursor = 1.0;

    for (final tier in tiers) {
      if (remaining <= 0) break;
      final tierEnd = tier.toKwh?.toDouble() ?? double.infinity;
      final tierSpan = tierEnd - cursor + 1;
      final inTier = remaining.clamp(0, tierSpan).toDouble();
      total += inTier * tier.pricePerKwh;
      remaining -= inTier;
      cursor = tierEnd + 1;
    }
    return total;
  }

  /// كلفة إضافية لجهاز جديد فوق استهلاك أساسي [baselineKwh].
  static double marginalCost(
    double baselineKwh,
    double additionalKwh, {
    IraqiBillingType type = IraqiBillingType.residential,
  }) {
    if (additionalKwh <= 0) return 0;
    return billForKwh(baselineKwh + additionalKwh, type: type) -
        billForKwh(baselineKwh, type: type);
  }

  /// متوسط سعر فعلي (دينار/كواط·س) بعد تطبيق الشرائح.
  static double effectiveRate(
    double monthlyKwh, {
    IraqiBillingType type = IraqiBillingType.residential,
  }) {
    if (monthlyKwh <= 0) return tiersFor(type).first.pricePerKwh;
    return billForKwh(monthlyKwh, type: type) / monthlyKwh;
  }

  /// تفصيل الفاتورة حسب الشرائح.
  static List<TierLine> breakdown(
    double monthlyKwh, {
    IraqiBillingType type = IraqiBillingType.residential,
  }) {
    if (monthlyKwh <= 0) return [];
    final tiers = tiersFor(type);
    var remaining = monthlyKwh;
    var cursor = 1.0;
    final lines = <TierLine>[];

    for (final tier in tiers) {
      if (remaining <= 0) break;
      final tierEnd = tier.toKwh?.toDouble() ?? double.infinity;
      final tierSpan = tierEnd - cursor + 1;
      final inTier = remaining.clamp(0, tierSpan).toDouble();
      if (inTier > 0) {
        lines.add(TierLine(
          label: tier.label,
          kwh: inTier,
          pricePerKwh: tier.pricePerKwh,
          subtotal: inTier * tier.pricePerKwh,
        ));
      }
      remaining -= inTier;
      cursor = tierEnd + 1;
    }
    return lines;
  }
}

enum IraqiBillingType { residential, commercial }

extension IraqiBillingTypeLabel on IraqiBillingType {
  String get label => switch (this) {
        IraqiBillingType.residential => 'منزلي (سكني)',
        IraqiBillingType.commercial => 'تجاري',
      };
}

class TariffTier {
  const TariffTier({
    required this.fromKwh,
    required this.toKwh,
    required this.pricePerKwh,
    required this.label,
  });

  final int fromKwh;
  final int? toKwh;
  final double pricePerKwh;
  final String label;
}

class TierLine {
  const TierLine({
    required this.label,
    required this.kwh,
    required this.pricePerKwh,
    required this.subtotal,
  });

  final String label;
  final double kwh;
  final double pricePerKwh;
  final double subtotal;
}
