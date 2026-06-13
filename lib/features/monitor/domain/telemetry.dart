import 'package:equatable/equatable.dart';

/// قراءة لحظية من منظومة الطاقة الشمسية.
class SolarTelemetry extends Equatable {
  const SolarTelemetry({
    required this.timestamp,
    required this.pvPowerW,
    required this.batterySocPercent,
    required this.batteryPowerW, // موجب = شحن، سالب = تفريغ
    required this.loadPowerW,
    required this.gridPowerW, // سحب من الوطني/المولد
  });

  final DateTime timestamp;
  final double pvPowerW;
  final double batterySocPercent;
  final double batteryPowerW;
  final double loadPowerW;
  final double gridPowerW;

  bool get batteryCharging => batteryPowerW > 50;
  bool get batteryDischarging => batteryPowerW < -50;
  bool get usingGrid => gridPowerW > 50;
  bool get socCritical => batterySocPercent < 20;

  /// نسبة الاكتفاء الذاتي اللحظي: كم من الحمل تغطيه الشمس والبطارية.
  double get selfSufficiency => loadPowerW <= 0
      ? 1
      : ((loadPowerW - gridPowerW) / loadPowerW).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [timestamp];
}
