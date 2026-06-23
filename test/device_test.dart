import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/features/ampere/domain/device.dart';
import 'package:ampere/features/ampere/data/device_catalog.dart';

void main() {
  group('Device — كيان الجهاز', () {
    test('runningAmps = watts / 220', () {
      const d = Device(id: 't', name: 'سبلت', category: 'تبريد', watts: 1300);
      expect(d.runningAmps, closeTo(1300 / 220, 0.01));
    });

    test('startupAmps = watts × surgeFactor / 220', () {
      const d = Device(
          id: 't', name: 'سبلت', category: 'تبريد', watts: 1300, surgeFactor: 3);
      expect(d.startupAmps, closeTo(1300 * 3 / 220, 0.01));
    });

    test('surgeFactor الافتراضي = 1.0', () {
      const d = Device(id: 't', name: 'لمبة', category: 'إنارة', watts: 10);
      expect(d.surgeFactor, 1.0);
      expect(d.startupAmps, d.runningAmps);
    });

    test('Equatable يقارن بالمعرف فقط', () {
      const a = Device(id: 'x', name: 'A', category: 'C', watts: 100);
      const b = Device(id: 'x', name: 'B', category: 'D', watts: 999);
      expect(a, equals(b));
    });

    test('أجهزة مختلفة المعرف ≠ متساوية', () {
      const a = Device(id: '1', name: 'A', category: 'C', watts: 100);
      const b = Device(id: '2', name: 'A', category: 'C', watts: 100);
      expect(a, isNot(equals(b)));
    });
  });

  group('DeviceCatalog — مكتبة الأجهزة', () {
    test('الكتالوج غير فارغ', () {
      expect(deviceCatalog, isNotEmpty);
    });

    test('كل جهاز له معرف فريد', () {
      final ids = deviceCatalog.map((d) => d.id).toSet();
      expect(ids.length, deviceCatalog.length);
    });

    test('كل جهاز له واط موجب', () {
      for (final d in deviceCatalog) {
        expect(d.watts, greaterThan(0), reason: '${d.name} watts should be > 0');
      }
    });

    test('كل جهاز له surgeFactor >= 1', () {
      for (final d in deviceCatalog) {
        expect(d.surgeFactor, greaterThanOrEqualTo(1),
            reason: '${d.name} surgeFactor should be >= 1');
      }
    });

    test('يوجد أجهزة تبريد ومطبخ وترفيه', () {
      final categories = deviceCatalog.map((d) => d.category).toSet();
      expect(categories, contains('تبريد'));
      expect(categories, contains('مطبخ'));
      expect(categories, contains('ترفيه ومكتب'));
    });

    test('الكتالوج يحتوي 35 جهاز على الأقل', () {
      expect(deviceCatalog.length, greaterThanOrEqualTo(35));
    });
  });
}
