import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/features/admin/domain/admin_models.dart';

void main() {
  group('AppFeature — ميزات التطبيق', () {
    test('كل ميزة لها تسمية ومفتاح', () {
      for (final f in AppFeature.values) {
        expect(f.label, isNotEmpty);
        expect(f.key, isNotEmpty);
      }
    });

    test('عدد الميزات = 9', () {
      expect(AppFeature.values.length, 9);
    });
  });

  group('PromoBanner — بنرات ترويجية', () {
    test('toJson ← fromJson رحلة كاملة', () {
      const banner = PromoBanner(
        id: 'b1',
        title: 'عرض الصيف',
        subtitle: 'خصم 20%',
        actionLabel: 'اعرف أكثر',
        actionRoute: '/offer',
        placements: ['home', 'cooling'],
        priority: 5,
      );
      final json = banner.toJson();
      final restored = PromoBanner.fromJson(json);
      expect(restored.id, 'b1');
      expect(restored.title, 'عرض الصيف');
      expect(restored.subtitle, 'خصم 20%');
      expect(restored.actionLabel, 'اعرف أكثر');
      expect(restored.placements, ['home', 'cooling']);
      expect(restored.priority, 5);
      expect(restored.active, isTrue);
    });

    test('fromJson يتعامل مع القيم الافتراضية', () {
      final r = PromoBanner.fromJson({
        'id': 'x',
        'title': 'test',
      });
      expect(r.subtitle, '');
      expect(r.backgroundHex, '#03252B');
      expect(r.accentHex, '#00E5FF');
      expect(r.placements, ['global']);
      expect(r.active, isTrue);
      expect(r.priority, 0);
    });

    test('copyWith يغير العنوان فقط', () {
      const banner = PromoBanner(id: 'b1', title: 'قديم');
      final copy = banner.copyWith(title: 'جديد');
      expect(copy.title, 'جديد');
      expect(copy.id, 'b1');
    });
  });

  group('PromoAnnouncement — إعلانات', () {
    test('toJson ← fromJson رحلة كاملة', () {
      const ann = PromoAnnouncement(
        id: 'a1',
        title: 'تحديث',
        body: 'ميزة جديدة',
        icon: 'update',
        active: false,
        priority: 3,
      );
      final json = ann.toJson();
      final restored = PromoAnnouncement.fromJson(json);
      expect(restored.id, 'a1');
      expect(restored.title, 'تحديث');
      expect(restored.body, 'ميزة جديدة');
      expect(restored.icon, 'update');
      expect(restored.active, isFalse);
      expect(restored.priority, 3);
    });

    test('fromJson يتعامل مع القيم الافتراضية', () {
      final r = PromoAnnouncement.fromJson({
        'id': 'x',
        'title': 'test',
        'body': 'body',
      });
      expect(r.icon, 'campaign');
      expect(r.active, isTrue);
      expect(r.priority, 0);
    });

    test('copyWith', () {
      const ann = PromoAnnouncement(id: 'a1', title: 'T', body: 'B');
      final copy = ann.copyWith(active: false);
      expect(copy.active, isFalse);
      expect(copy.title, 'T');
    });
  });

  group('AdminState — حالة الأدمن', () {
    test('الحالة الافتراضية', () {
      const state = AdminState();
      expect(state.isAuthenticated, isFalse);
      expect(state.featureFlags, isEmpty);
      expect(state.banners, isEmpty);
      expect(state.announcements, isEmpty);
      expect(state.sessionExpiresAt, isNull);
    });

    test('isFeatureEnabled يعيد true افتراضياً', () {
      const state = AdminState();
      expect(state.isFeatureEnabled(AppFeature.cooling), isTrue);
      expect(state.isFeatureEnabled(AppFeature.scanner), isTrue);
    });

    test('isFeatureEnabled يحترم العلامات', () {
      const state = AdminState(featureFlags: {'cooling': false, 'scanner': true});
      expect(state.isFeatureEnabled(AppFeature.cooling), isFalse);
      expect(state.isFeatureEnabled(AppFeature.scanner), isTrue);
    });

    test('activeBannersFor يُرشّح ويرتّب حسب الأولوية', () {
      final state = AdminState(banners: [
        const PromoBanner(
            id: 'b1', title: 'Low', placements: ['home'], priority: 1),
        const PromoBanner(
            id: 'b2', title: 'High', placements: ['home'], priority: 10),
        const PromoBanner(
            id: 'b3',
            title: 'Inactive',
            placements: ['home'],
            active: false),
        const PromoBanner(
            id: 'b4', title: 'Other', placements: ['cooling'], priority: 5),
      ]);
      final home = state.activeBannersFor('home');
      expect(home.length, 2);
      expect(home.first.title, 'High');
      expect(home.last.title, 'Low');
    });

    test('copyWith يغير المصادقة فقط', () {
      const state = AdminState();
      final copy = state.copyWith(isAuthenticated: true);
      expect(copy.isAuthenticated, isTrue);
      expect(copy.featureFlags, isEmpty);
    });

    test('copyWith clearSession يمسح تاريخ الجلسة', () {
      final state = AdminState(sessionExpiresAt: DateTime(2026, 12, 31));
      final copy = state.copyWith(clearSession: true);
      expect(copy.sessionExpiresAt, isNull);
    });
  });

  group('ثوابت الأدمن', () {
    test('kSecretTabSequence يحتوي 5 عناصر', () {
      expect(kSecretTabSequence.length, 5);
    });

    test('kDefaultAdminPattern يحتوي 9 عناصر (شبكة 3×3)', () {
      expect(kDefaultAdminPattern.length, 9);
      expect(kDefaultAdminPattern.toSet().length, 9);
    });
  });
}
