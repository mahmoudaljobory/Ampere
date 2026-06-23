import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/features/directory/domain/listing.dart';

void main() {
  group('Review — تقييم', () {
    test('toJson ← fromJson رحلة كاملة', () {
      final review = Review(
        id: 'r1',
        authorName: 'أحمد',
        rating: 5,
        comment: 'ممتاز',
        date: DateTime(2026, 6, 1),
        verifiedPurchase: true,
      );
      final json = review.toJson();
      final restored = Review.fromJson(json);
      expect(restored.id, 'r1');
      expect(restored.authorName, 'أحمد');
      expect(restored.rating, 5);
      expect(restored.comment, 'ممتاز');
      expect(restored.verifiedPurchase, isTrue);
    });

    test('fromJson بدون verifiedPurchase = false', () {
      final r = Review.fromJson({
        'id': 'r2',
        'authorName': 'سالم',
        'rating': 3,
        'comment': 'جيد',
        'date': '2026-06-01T00:00:00.000',
      });
      expect(r.verifiedPurchase, isFalse);
    });
  });

  group('Listing — معرض', () {
    final listing = Listing(
      id: 'l1',
      name: 'معرض النور',
      category: BusinessCategory.cooling,
      address: 'بغداد',
      latitude: 33.3,
      longitude: 44.4,
      phone: '07700000000',
      reviews: [
        Review(
          id: 'r1',
          authorName: 'أ',
          rating: 4,
          comment: 'جيد',
          date: DateTime(2026),
        ),
        Review(
          id: 'r2',
          authorName: 'ب',
          rating: 2,
          comment: 'سيء',
          date: DateTime(2026),
        ),
      ],
    );

    test('avgRating يحسب المتوسط', () {
      expect(listing.avgRating, closeTo(3, 0.01));
    });

    test('reviewCount يعيد العدد الصحيح', () {
      expect(listing.reviewCount, 2);
    });

    test('بدون تقييمات avgRating = 0', () {
      const empty = Listing(
        id: 'e',
        name: 'فارغ',
        category: BusinessCategory.electronics,
        address: 'x',
        latitude: 0,
        longitude: 0,
        phone: '0',
      );
      expect(empty.avgRating, 0);
    });

    test('priceLabel يعيد علامات الدولار', () {
      expect(listing.priceLabel, '\$\$');
    });

    test('copyWith يغير الاسم فقط', () {
      final copy = listing.copyWith(name: 'معرض جديد');
      expect(copy.name, 'معرض جديد');
      expect(copy.id, 'l1');
      expect(copy.phone, '07700000000');
    });

    test('toJson ← fromJson رحلة كاملة', () {
      final json = listing.toJson();
      final restored = Listing.fromJson(json);
      expect(restored.id, listing.id);
      expect(restored.name, listing.name);
      expect(restored.category, listing.category);
      expect(restored.latitude, listing.latitude);
      expect(restored.reviews.length, listing.reviews.length);
    });

    test('fromJson يتعامل مع القيم الافتراضية', () {
      final r = Listing.fromJson({
        'id': 'x',
        'name': 'test',
        'category': 'cooling',
        'address': 'addr',
        'latitude': 33.0,
        'longitude': 44.0,
        'phone': '000',
      });
      expect(r.priceLevel, 2);
      expect(r.verified, isFalse);
      expect(r.featured, isFalse);
      expect(r.reviews, isEmpty);
      expect(r.brands, isEmpty);
    });
  });

  group('Technician — فني', () {
    final tech = Technician(
      id: 't1',
      name: 'حسين',
      specialty: BusinessCategory.cooling,
      phone: '077',
      fixedRates: {'صيانة سبلت': 25000, 'تنظيف': 15000},
      reviews: [
        Review(
          id: 'r1',
          authorName: 'أ',
          rating: 5,
          comment: 'ممتاز',
          date: DateTime(2026),
        ),
      ],
      yearsExperience: 10,
      areas: ['بغداد', 'كربلاء'],
    );

    test('avgRating يعمل بشكل صحيح', () {
      expect(tech.avgRating, 5.0);
    });

    test('reviewCount', () {
      expect(tech.reviewCount, 1);
    });

    test('copyWith يغير التخصص', () {
      final copy = tech.copyWith(specialty: BusinessCategory.solar);
      expect(copy.specialty, BusinessCategory.solar);
      expect(copy.name, 'حسين');
    });

    test('toJson ← fromJson رحلة كاملة', () {
      final json = tech.toJson();
      final restored = Technician.fromJson(json);
      expect(restored.id, 't1');
      expect(restored.name, 'حسين');
      expect(restored.fixedRates['صيانة سبلت'], 25000);
      expect(restored.areas, contains('بغداد'));
      expect(restored.yearsExperience, 10);
    });

    test('fromJson يتعامل مع القيم الافتراضية', () {
      final r = Technician.fromJson({
        'id': 'x',
        'name': 'test',
        'specialty': 'cooling',
        'phone': '000',
        'fixedRates': {'a': 1000},
      });
      expect(r.verified, isFalse);
      expect(r.yearsExperience, 1);
      expect(r.areas, isEmpty);
      expect(r.reviews, isEmpty);
    });
  });

  group('BusinessCategory — فئات الأعمال', () {
    test('كل فئة لها تسمية', () {
      for (final cat in BusinessCategory.values) {
        expect(cat.label, isNotEmpty);
      }
    });

    test('عدد الفئات = 5', () {
      expect(BusinessCategory.values.length, 5);
    });
  });
}
