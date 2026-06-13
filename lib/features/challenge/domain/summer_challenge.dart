class ChallengeCheck {
  const ChallengeCheck({
    required this.label,
    required this.passed,
    required this.critical,
    this.hint = '',
  });

  final String label;
  final bool passed;
  final bool critical;
  final String hint;
}

class SummerChallengeResult {
  const SummerChallengeResult({
    required this.checks,
    required this.score,
    required this.badge,
    required this.headline,
    required this.shareMessage,
  });

  final List<ChallengeCheck> checks;
  final int score;
  final String badge;
  final String headline;
  final String shareMessage;

  bool get ready => score >= 70;
}

/// «تحدي 50 درجة» — جاهزية البيت قبل صيف العراق.
class SummerChallenge {
  SummerChallengeResult evaluate({
    required double totalLoadAmps,
    required double nationalAmps,
    required double generatorAmps,
    required bool overGenerator,
    required bool nearNationalLimit,
    required int deviceCount,
    required double monthlyKwh,
    required bool hasCoolingCalc,
  }) {
    final checks = <ChallengeCheck>[
      ChallengeCheck(
        label: 'حملك لا يتجاوز المولدة',
        passed: !overGenerator,
        critical: true,
        hint: 'خفّض الأجهزة أو زِد اشتراك المولدة',
      ),
      ChallengeCheck(
        label: 'قاطع الوطني آمن (أقل من 80%)',
        passed: !nearNationalLimit,
        critical: true,
        hint: 'لا تضف أجهزة كبيرة قبل التأكد',
      ),
      ChallengeCheck(
        label: 'ملف البيت مكتمل (3+ أجهزة)',
        passed: deviceCount >= 3,
        critical: false,
        hint: 'أضف أجهزتك الرئيسية لحسبة دقيقة',
      ),
      ChallengeCheck(
        label: 'معرفة استهلاكك الشهري',
        passed: monthlyKwh > 50,
        critical: false,
        hint: 'أضف الثلاجة والسبلتات والإضاءة',
      ),
      ChallengeCheck(
        label: 'حسبة التبريد جاهزة',
        passed: hasCoolingCalc,
        critical: false,
        hint: 'احسب سعة السبلت من تبويب التبريد',
      ),
      ChallengeCheck(
        label: 'فجوة احتياطية 20% على المولدة',
        passed: generatorAmps > 0 &&
            totalLoadAmps <= generatorAmps * 0.8,
        critical: false,
        hint: 'اترك هامشاً لإقلاع الضواغط',
      ),
    ];

    final passed = checks.where((c) => c.passed).length;
    final score = ((passed / checks.length) * 100).round();
    String badge;
    String headline;
    if (score >= 85) {
      badge = '🏆 بيت جاهز للصيف 2026';
      headline = 'بيتك مجهّز لصيف 50°';
    } else if (score >= 60) {
      badge = '⚡ جاهزية جيدة';
      headline = 'قريب من الجاهزية — بعض النقاط تحتاج انتباه';
    } else {
      badge = '⚠️ يحتاج تجهيز';
      headline = 'خطر قطع وطفي أجهزة عند ذروة الحر';
    }

    return SummerChallengeResult(
      checks: checks,
      score: score,
      badge: badge,
      headline: headline,
      shareMessage:
          '$badge — نتيجتي $score/100 في تحدي 50 درجة بتطبيق أمبير ⚡',
    );
  }
}
