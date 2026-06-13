import 'package:equatable/equatable.dart';

import '../../ampere/domain/device.dart';

/// نتيجة قراءة لوحة مواصفات جهاز عبر «عين أمبير».
class ScanResult extends Equatable {
  const ScanResult({
    required this.name,
    required this.watts,
    this.volts = 220,
    this.amps,
    this.category = 'ممسوح',
    this.brand,
    this.model,
    this.notes,
    this.confidence = 1.0,
  });

  final String name;
  final double watts;
  final double volts;
  final double? amps;
  final String category;
  final String? brand;
  final String? model;
  final String? notes;
  final double confidence;

  /// تحويل النتيجة لجهاز يدخل مسار الحساب الاعتيادي مباشرة.
  Device toDevice() => Device(
        id: 'scan_${DateTime.now().millisecondsSinceEpoch}',
        name: brand != null ? '$name ($brand)' : name,
        category: category,
        watts: watts,
        surgeFactor: _looksLikeCompressor ? 3 : 1.2,
      );

  bool get _looksLikeCompressor {
    final t = '$name $category ${notes ?? ''}';
    return t.contains('سبلت') ||
        t.contains('مكيف') ||
        t.contains('ثلاجة') ||
        t.contains('مجمدة') ||
        t.contains('ضاغط') ||
        t.contains('مضخة');
  }

  factory ScanResult.fromJson(Map<String, dynamic> j) => ScanResult(
        name: (j['name'] ?? 'جهاز غير معروف') as String,
        watts: ((j['watts'] ?? 0) as num).toDouble(),
        volts: ((j['volts'] ?? 220) as num).toDouble(),
        amps: (j['amps'] as num?)?.toDouble(),
        category: (j['category'] ?? 'ممسوح') as String,
        brand: j['brand'] as String?,
        model: j['model'] as String?,
        notes: j['notes'] as String?,
        confidence: ((j['confidence'] ?? 1.0) as num).toDouble(),
      );

  @override
  List<Object?> get props => [name, watts, volts, model];
}
