/// كشف غش البائع — مقارنة ادعاء المعرض بلوحة المواصفات.
class ScamAnalysis {
  const ScamAnalysis({
    required this.claimedWatts,
    required this.actualWatts,
    required this.overstatementPercent,
    required this.estimatedOverpayIqd,
    required this.verdict,
    required this.isScam,
  });

  final double claimedWatts;
  final double actualWatts;
  final double overstatementPercent;
  final double estimatedOverpayIqd;
  final String verdict;
  final bool isScam;
}

class ScamDetector {
  /// تقدير زيادة تكلفة شهرية عند ادعاء قدرة أعلى (سبلت/جهاز).
  static const _monthlyHours = 8 * 30;
  static const _avgKwhPrice = 35.0; // متوسط شريحة ثانية

  ScamAnalysis analyze({
    required double actualWatts,
    required double claimedWatts,
  }) {
    if (claimedWatts <= 0 || actualWatts <= 0) {
      return ScamAnalysis(
        claimedWatts: claimedWatts,
        actualWatts: actualWatts,
        overstatementPercent: 0,
        estimatedOverpayIqd: 0,
        verdict: 'أدخل قدرة البائع للمقارنة',
        isScam: false,
      );
    }

    final overPct =
        ((claimedWatts - actualWatts) / actualWatts * 100).clamp(-100, 500);
    final extraKwh =
        ((claimedWatts - actualWatts) / 1000 * _monthlyHours).clamp(0, 9999);
    final overpay = extraKwh * _avgKwhPrice;
    final isScam = overPct > 15;

    String verdict;
    if (overPct > 30) {
      verdict =
          '🚨 غش واضح — البائع يبالغ ${overPct.round()}% عن اللوحة الحقيقية';
    } else if (overPct > 15) {
      verdict = '⚠️ مبالغة محتملة — فرق ${overPct.round()}% عن المواصفات';
    } else if (overPct < -10) {
      verdict = '✅ اللوحة تؤكد قدرة أعلى مما ادّعى البائع — صفقة جيدة';
    } else {
      verdict = '✅ ادعاء البائع متوافق مع لوحة المواصفات';
    }

    return ScamAnalysis(
      claimedWatts: claimedWatts,
      actualWatts: actualWatts,
      overstatementPercent: overPct.toDouble(),
      estimatedOverpayIqd: overpay.toDouble(),
      verdict: verdict,
      isScam: isScam,
    );
  }

  /// تحويل طن تبريد ل واط تقريبي (1 طن ≈ 3500 واط تبريد فعلي).
  static double tonsToWatts(double tons) => tons * 3500;
}
