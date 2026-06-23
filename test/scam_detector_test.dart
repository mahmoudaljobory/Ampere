import 'package:flutter_test/flutter_test.dart';

import 'package:ampere/features/scanner/domain/scam_detector.dart';

void main() {
  final detector = ScamDetector();

  group('ScamDetector — كشف غش البائع', () {
    test('ادعاء مطابق = ليس غش', () {
      final r = detector.analyze(actualWatts: 1300, claimedWatts: 1300);
      expect(r.isScam, isFalse);
      expect(r.overstatementPercent, closeTo(0, 0.1));
      expect(r.verdict, contains('متوافق'));
    });

    test('مبالغة 10% = ليس غش (ضمن الهامش)', () {
      final r = detector.analyze(actualWatts: 1000, claimedWatts: 1100);
      expect(r.isScam, isFalse);
      expect(r.overstatementPercent, closeTo(10, 0.1));
    });

    test('مبالغة 20% = غش محتمل', () {
      final r = detector.analyze(actualWatts: 1000, claimedWatts: 1200);
      expect(r.isScam, isTrue);
      expect(r.overstatementPercent, closeTo(20, 0.1));
      expect(r.verdict, contains('مبالغة'));
    });

    test('مبالغة 50% = غش واضح', () {
      final r = detector.analyze(actualWatts: 1000, claimedWatts: 1500);
      expect(r.isScam, isTrue);
      expect(r.overstatementPercent, closeTo(50, 0.1));
      expect(r.verdict, contains('غش'));
    });

    test('ادعاء أقل من الواقع = صفقة جيدة', () {
      final r = detector.analyze(actualWatts: 1500, claimedWatts: 1200);
      expect(r.isScam, isFalse);
      expect(r.overstatementPercent, lessThan(0));
      expect(r.verdict, contains('صفقة'));
    });

    test('قدرة صفر = لا تحليل', () {
      final r = detector.analyze(actualWatts: 0, claimedWatts: 1000);
      expect(r.isScam, isFalse);
      expect(r.overstatementPercent, 0);
    });

    test('ادعاء صفر = لا تحليل', () {
      final r = detector.analyze(actualWatts: 1000, claimedWatts: 0);
      expect(r.isScam, isFalse);
    });

    test('تقدير الزيادة الشهرية موجب عند مبالغة', () {
      final r = detector.analyze(actualWatts: 1000, claimedWatts: 1500);
      expect(r.estimatedOverpayIqd, greaterThan(0));
    });

    test('tonsToWatts يحول طن لواط', () {
      expect(ScamDetector.tonsToWatts(1), 3500);
      expect(ScamDetector.tonsToWatts(2), 7000);
      expect(ScamDetector.tonsToWatts(1.5), 5250);
    });
  });
}
