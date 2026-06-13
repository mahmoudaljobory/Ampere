import '../../../core/domain/iraqi_electricity_tariff.dart';
import '../../../core/utils/formatters.dart';

class BillAnalysis {
  const BillAnalysis({
    required this.consumptionKwh,
    required this.expectedBill,
    required this.breakdown,
    required this.effectiveRate,
    required this.tierLabel,
    required this.verdict,
    this.actualBill,
    this.difference,
    this.isOvercharged,
    this.nextMonthEstimate,
  });

  final double consumptionKwh;
  final double expectedBill;
  final List<TierLine> breakdown;
  final double effectiveRate;
  final String tierLabel;
  final String verdict;
  final double? actualBill;
  final double? difference;
  final bool? isOvercharged;
  final double? nextMonthEstimate;
}

class BillCalculator {
  BillAnalysis analyze({
    required double previousReading,
    required double currentReading,
    double? actualBillPaid,
  }) {
    final consumption = (currentReading - previousReading).clamp(0, 999999).toDouble();
    final expected = IraqiElectricityTariff.billForKwh(consumption);
    final breakdown = IraqiElectricityTariff.breakdown(consumption);
    final rate = IraqiElectricityTariff.effectiveRate(consumption);
    final tier = _tierLabel(consumption);

    double? diff;
    bool? over;
    String verdict;
    if (actualBillPaid != null && actualBillPaid > 0) {
      diff = actualBillPaid - expected;
      over = diff > expected * 0.08; // هامش 8% للتقريب والرسوم
      verdict = over
          ? '⚠️ الفاتورة أعلى من المتوقع بـ ${iqd(diff.abs())} — تحقق من العداد أو الشريحة'
          : diff < -expected * 0.08
              ? '✅ فاتورتك أقل من المتوقع — ربما استفدت من شريحة منخفضة'
              : '✅ فاتورتك ضمن النطاق المتوقع حسب شرائح الوزارة';
    } else {
      verdict = 'الفاتورة المتوقعة حسب تعرفة وزارة الكهرباء العراقية';
    }

    final nextEst = IraqiElectricityTariff.billForKwh(consumption * 1.1);

    return BillAnalysis(
      consumptionKwh: consumption,
      expectedBill: expected,
      breakdown: breakdown,
      effectiveRate: rate,
      tierLabel: tier,
      verdict: verdict,
      actualBill: actualBillPaid,
      difference: diff,
      isOvercharged: over,
      nextMonthEstimate: nextEst,
    );
  }

  String _tierLabel(double kwh) {
    if (kwh <= 1500) return 'الشريحة الأولى (مدعومة)';
    if (kwh <= 3000) return 'الشريحة الثانية';
    if (kwh <= 4000) return 'الشريحة الثالثة';
    return 'الشريحة الرابعة (استهلاك عالي)';
  }
}
