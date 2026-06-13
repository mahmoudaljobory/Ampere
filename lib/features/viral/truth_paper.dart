import '../report/presentation/report_card.dart';

/// مصنع «ورقة الحقيقة» — بطاقات جاهزة للمشاركة الفايروسية.
class TruthPaper {
  TruthPaper._();

  static ReportCardData profileTruth({
    required String area,
    required double totalAmps,
    required double nationalAmps,
    required double generatorAmps,
    required double nationalCost,
    required double generatorCost,
    required bool overGenerator,
    required bool nearLimit,
  }) {
    final headline = overGenerator
        ? '⚠️ خطر قاطع المولدة'
        : nearLimit
            ? '⚡ قربت سعة الوطني'
            : '✅ حملك ضمن الآمن';
    return ReportCardData(
      title: 'ورقة الحقيقة',
      headline: headline,
      subtitle: 'بيت في $area — حسبة أمبير رسمية',
      areaName: area,
      verdict: overGenerator
          ? 'حملك ${totalAmps.toStringAsFixed(1)} أمبير > اشتراكك ${generatorAmps.round()} أمبير'
          : 'الحمل الكلي ${totalAmps.toStringAsFixed(1)} أمبير',
      alertLevel: overGenerator
          ? TruthAlertLevel.danger
          : nearLimit
              ? TruthAlertLevel.warn
              : TruthAlertLevel.ok,
      rows: [
        ('حمل البيت', '${totalAmps.toStringAsFixed(1)} أمبير'),
        ('قاطع الوطني', '${nationalAmps.round()} أمبير'),
        ('اشتراك المولدة', '${generatorAmps.round()} أمبير'),
        ('كلفة الوطني/شهر', _iqd(nationalCost)),
        ('كلفة المولدة/شهر', _iqd(generatorCost)),
      ],
    );
  }

  static ReportCardData billTruth({
    required String area,
    required double consumptionKwh,
    required double expectedBill,
    required String verdict,
    double? actualBill,
  }) =>
      ReportCardData(
        title: 'فاتورة الكهرباء',
        headline: _iqd(expectedBill),
        subtitle: '$area — ${consumptionKwh.round()} كواط·س هذا الشهر',
        areaName: area,
        verdict: verdict,
        alertLevel: verdict.contains('⚠️')
            ? TruthAlertLevel.warn
            : TruthAlertLevel.ok,
        rows: [
          ('الاستهلاك', '${consumptionKwh.round()} كواط·س'),
          ('المتوقع حسب الوزارة', _iqd(expectedBill)),
          if (actualBill != null) ('المكتوب بالفاتورة', _iqd(actualBill)),
        ],
      );

  static ReportCardData scamTruth({
    required double claimedWatts,
    required double actualWatts,
    required String verdict,
    required double overpay,
  }) =>
      ReportCardData(
        title: 'كاشف الغش',
        headline: verdict.contains('🚨') ? 'غش مكتشف!' : 'فحص اللوحة',
        subtitle: 'عين أمبير — مقارنة البائع بالواقع',
        verdict: verdict,
        alertLevel: verdict.contains('🚨')
            ? TruthAlertLevel.danger
            : verdict.contains('⚠️')
                ? TruthAlertLevel.warn
                : TruthAlertLevel.ok,
        rows: [
          ('ادّعى البائع', '${claimedWatts.round()} واط'),
          ('اللوحة الحقيقية', '${actualWatts.round()} واط'),
          if (overpay > 0) ('زيادة تكلفة/شهر', _iqd(overpay)),
        ],
      );

  static ReportCardData buildingTruth({
    required String buildingName,
    required double totalAmps,
    required double generatorAmps,
    required double monthlyCost,
    required String verdict,
  }) =>
      ReportCardData(
        title: 'مولدة البناية',
        headline: _iqd(monthlyCost),
        subtitle: buildingName,
        verdict: verdict,
        alertLevel: verdict.contains('⚠️')
            ? TruthAlertLevel.danger
            : TruthAlertLevel.ok,
        rows: [
          ('حمل البناية', '${totalAmps.toStringAsFixed(1)} أمبير'),
          ('سعة المولدة', '${generatorAmps.round()} أمبير'),
        ],
      );

  static ReportCardData challengeTruth({
    required int score,
    required String badge,
    required String area,
  }) =>
      ReportCardData(
        title: 'تحدي 50 درجة',
        headline: '$score/100',
        subtitle: badge,
        areaName: area,
        verdict: score >= 70
            ? '🏆 بيتي جاهز لصيف العراق'
            : '⚡ لسه محتاج تجهيز قبل الحر',
        alertLevel:
            score >= 70 ? TruthAlertLevel.ok : TruthAlertLevel.warn,
        rows: [
          ('النتيجة', '$score%'),
          ('الشارة', badge),
        ],
      );

  static String _iqd(double v) =>
      '${v.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} د.ع';
}
