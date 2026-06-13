import 'package:equatable/equatable.dart';

import '../../../core/domain/iraqi_electricity_tariff.dart';
import 'device.dart';

/// إعدادات الطاقة الخاصة بمنطقة المستخدم.
class EnergySettings extends Equatable {
  const EnergySettings({
    this.monthlyBaselineKwh = 0,
    this.generatorPricePerAmp = 12000,
    this.nationalHoursPerDay = 12,
    this.billingType = IraqiBillingType.residential,
  });

  /// استهلاك المنزل الشهري على الوطني قبل إضافة الجهاز (كواط·س).
  final double monthlyBaselineKwh;
  final double generatorPricePerAmp;
  final double nationalHoursPerDay;
  final IraqiBillingType billingType;

  double get nationalShare =>
      (nationalHoursPerDay / 24).clamp(0.0, 1.0);

  double get generatorShare => 1 - nationalShare;

  @override
  List<Object?> get props => [
        monthlyBaselineKwh,
        generatorPricePerAmp,
        nationalHoursPerDay,
        billingType,
      ];
}

class DeviceCostResult extends Equatable {
  const DeviceCostResult({
    required this.device,
    required this.hoursPerDay,
    required this.runningAmps,
    required this.startupAmps,
    required this.monthlyKwh,
    required this.nationalMonthlyKwh,
    required this.nationalMonthlyCost,
    required this.nationalTierLines,
    required this.generatorAmpsNeeded,
    required this.generatorMonthlyCost,
  });

  final Device device;
  final double hoursPerDay;
  final double runningAmps;
  final double startupAmps;
  final double monthlyKwh;
  final double nationalMonthlyKwh;
  final double nationalMonthlyCost;
  final List<TierLine> nationalTierLines;
  final int generatorAmpsNeeded;
  final double generatorMonthlyCost;

  double get totalMonthlyCost => nationalMonthlyCost + generatorMonthlyCost;

  @override
  List<Object?> get props => [device, hoursPerDay];
}

class CostCalculator {
  DeviceCostResult forDevice(
    Device d, {
    required double hoursPerDay,
    required EnergySettings settings,
  }) {
    final monthlyKwh = (d.watts / 1000) * hoursPerDay * 30;
    final nationalMonthlyKwh = monthlyKwh * settings.nationalShare;
    final baselineNationalKwh =
        settings.monthlyBaselineKwh * settings.nationalShare;

    final nationalCost = IraqiElectricityTariff.marginalCost(
      baselineNationalKwh,
      nationalMonthlyKwh,
      type: settings.billingType,
    );

    final totalNationalAfter =
        baselineNationalKwh + nationalMonthlyKwh;
    final tierLines = IraqiElectricityTariff.breakdown(
      totalNationalAfter,
      type: settings.billingType,
    );

    final genAmps = d.runningAmps.ceil();
    final genCost =
        genAmps * settings.generatorPricePerAmp * settings.generatorShare;

    return DeviceCostResult(
      device: d,
      hoursPerDay: hoursPerDay,
      runningAmps: d.runningAmps,
      startupAmps: d.startupAmps,
      monthlyKwh: monthlyKwh,
      nationalMonthlyKwh: nationalMonthlyKwh,
      nationalMonthlyCost: nationalCost,
      nationalTierLines: tierLines,
      generatorAmpsNeeded: genAmps,
      generatorMonthlyCost: genCost,
    );
  }

  /// فاتورة وطنية شهرية لاستهلاك كامل (ملف البيت).
  static double householdNationalBill({
    required double totalMonthlyKwh,
    required EnergySettings settings,
  }) {
    final nationalKwh = totalMonthlyKwh * settings.nationalShare;
    return IraqiElectricityTariff.billForKwh(
      nationalKwh,
      type: settings.billingType,
    );
  }
}
