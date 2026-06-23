import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/features/monitor/domain/telemetry.dart';

void main() {
  group('SolarTelemetry — قراءة لحظية', () {
    test('بطارية تشحن عند batteryPowerW > 50', () {
      final t = SolarTelemetry(
        timestamp: DateTime(2026, 7, 1, 12),
        pvPowerW: 3000,
        batterySocPercent: 60,
        batteryPowerW: 500,
        loadPowerW: 1000,
        gridPowerW: 0,
      );
      expect(t.batteryCharging, isTrue);
      expect(t.batteryDischarging, isFalse);
    });

    test('بطارية تفرّغ عند batteryPowerW < -50', () {
      final t = SolarTelemetry(
        timestamp: DateTime(2026, 7, 1, 22),
        pvPowerW: 0,
        batterySocPercent: 40,
        batteryPowerW: -800,
        loadPowerW: 1000,
        gridPowerW: 200,
      );
      expect(t.batteryDischarging, isTrue);
      expect(t.batteryCharging, isFalse);
    });

    test('سحب من الشبكة عند gridPowerW > 50', () {
      final t = SolarTelemetry(
        timestamp: DateTime(2026, 7, 1, 20),
        pvPowerW: 0,
        batterySocPercent: 10,
        batteryPowerW: 0,
        loadPowerW: 2000,
        gridPowerW: 2000,
      );
      expect(t.usingGrid, isTrue);
    });

    test('socCritical عند البطارية أقل من 20%', () {
      final t = SolarTelemetry(
        timestamp: DateTime(2026, 7, 1),
        pvPowerW: 0,
        batterySocPercent: 15,
        batteryPowerW: 0,
        loadPowerW: 0,
        gridPowerW: 0,
      );
      expect(t.socCritical, isTrue);
    });

    test('socCritical = false عند 20% أو أكثر', () {
      final t = SolarTelemetry(
        timestamp: DateTime(2026, 7, 1),
        pvPowerW: 0,
        batterySocPercent: 25,
        batteryPowerW: 0,
        loadPowerW: 0,
        gridPowerW: 0,
      );
      expect(t.socCritical, isFalse);
    });

    test('selfSufficiency = 1 بدون حمل', () {
      final t = SolarTelemetry(
        timestamp: DateTime(2026, 7, 1),
        pvPowerW: 3000,
        batterySocPercent: 80,
        batteryPowerW: 0,
        loadPowerW: 0,
        gridPowerW: 0,
      );
      expect(t.selfSufficiency, 1);
    });

    test('selfSufficiency = 0 عند الاعتماد الكامل على الشبكة', () {
      final t = SolarTelemetry(
        timestamp: DateTime(2026, 7, 1),
        pvPowerW: 0,
        batterySocPercent: 0,
        batteryPowerW: 0,
        loadPowerW: 2000,
        gridPowerW: 2000,
      );
      expect(t.selfSufficiency, closeTo(0, 0.01));
    });

    test('selfSufficiency جزئي = 50%', () {
      final t = SolarTelemetry(
        timestamp: DateTime(2026, 7, 1),
        pvPowerW: 1000,
        batterySocPercent: 50,
        batteryPowerW: 0,
        loadPowerW: 2000,
        gridPowerW: 1000,
      );
      expect(t.selfSufficiency, closeTo(0.5, 0.01));
    });

    test('batteryPowerW بين -50 و 50 = لا شحن ولا تفريغ', () {
      final t = SolarTelemetry(
        timestamp: DateTime(2026, 7, 1),
        pvPowerW: 500,
        batterySocPercent: 70,
        batteryPowerW: 30,
        loadPowerW: 500,
        gridPowerW: 0,
      );
      expect(t.batteryCharging, isFalse);
      expect(t.batteryDischarging, isFalse);
    });
  });
}
