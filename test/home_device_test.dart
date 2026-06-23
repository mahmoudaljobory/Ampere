import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/features/profile/domain/home_device.dart';

void main() {
  group('HomeDevice — جهاز ملف البيت', () {
    const hd = HomeDevice(
      deviceId: 'split_1',
      name: 'سبلت 1 طن',
      watts: 1300,
      quantity: 2,
      hoursPerDay: 8,
    );

    test('totalAmps = (watts × quantity) / 220', () {
      expect(hd.totalAmps, closeTo(2600 / 220, 0.01));
    });

    test('monthlyKwh = (watts × qty / 1000) × hours × 30', () {
      expect(hd.monthlyKwh, closeTo(2600 / 1000 * 8 * 30, 0.5));
    });

    test('copyWith يحافظ على البقية', () {
      final copy = hd.copyWith(quantity: 3);
      expect(copy.quantity, 3);
      expect(copy.hoursPerDay, 8);
      expect(copy.name, 'سبلت 1 طن');
      expect(copy.watts, 1300);
    });

    test('copyWith ساعات فقط', () {
      final copy = hd.copyWith(hoursPerDay: 12);
      expect(copy.hoursPerDay, 12);
      expect(copy.quantity, 2);
    });

    test('toJson ← fromJson رحلة كاملة', () {
      final json = hd.toJson();
      final restored = HomeDevice.fromJson(json);
      expect(restored.deviceId, hd.deviceId);
      expect(restored.name, hd.name);
      expect(restored.watts, hd.watts);
      expect(restored.quantity, hd.quantity);
      expect(restored.hoursPerDay, hd.hoursPerDay);
    });

    test('fromJson يتعامل مع القيم الافتراضية', () {
      final restored = HomeDevice.fromJson({
        'deviceId': 'fan',
        'name': 'مروحة',
        'watts': 75,
      });
      expect(restored.quantity, 1);
      expect(restored.hoursPerDay, 6);
    });

    test('Equatable يقارن بالمعرف والكمية والساعات', () {
      const a = HomeDevice(
          deviceId: 'x', name: 'A', watts: 100, quantity: 1, hoursPerDay: 6);
      const b = HomeDevice(
          deviceId: 'x', name: 'A', watts: 100, quantity: 1, hoursPerDay: 6);
      const c = HomeDevice(
          deviceId: 'x', name: 'A', watts: 100, quantity: 2, hoursPerDay: 6);
      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });

    test('جهاز واحد بساعات افتراضية', () {
      const single = HomeDevice(deviceId: 'led', name: 'لمبة', watts: 10);
      expect(single.quantity, 1);
      expect(single.hoursPerDay, 6);
      expect(single.totalAmps, closeTo(10 / 220, 0.001));
      expect(single.monthlyKwh, closeTo(10 / 1000 * 6 * 30, 0.01));
    });
  });
}
