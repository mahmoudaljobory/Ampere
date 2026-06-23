import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/utils/logger.dart';

class OutageReport {
  const OutageReport({
    required this.id,
    required this.area,
    required this.nationalHours,
    required this.reportedAt,
    this.note = '',
    this.generatorOk = true,
  });

  final String id;
  final String area;
  final double nationalHours;
  final DateTime reportedAt;
  final String note;
  final bool generatorOk;

  Map<String, dynamic> toJson() => {
        'id': id,
        'area': area,
        'nationalHours': nationalHours,
        'reportedAt': reportedAt.toIso8601String(),
        'note': note,
        'generatorOk': generatorOk,
      };

  factory OutageReport.fromJson(Map<String, dynamic> j) => OutageReport(
        id: j['id'] as String,
        area: j['area'] as String,
        nationalHours: (j['nationalHours'] as num).toDouble(),
        reportedAt: DateTime.parse(j['reportedAt'] as String),
        note: (j['note'] as String?) ?? '',
        generatorOk: (j['generatorOk'] as bool?) ?? true,
      );
}

class AreaOutageSummary {
  const AreaOutageSummary({
    required this.area,
    required this.avgNationalHours,
    required this.reportCount,
    required this.lastUpdated,
    required this.generatorOkRatio,
  });

  final String area;
  final double avgNationalHours;
  final int reportCount;
  final DateTime lastUpdated;
  final double generatorOkRatio;
}

/// تقارير تعاونية لساعات تجهيز الوطني — تُخزَّن محلياً وتُجمَّع حسب المنطقة.
class OutageRepository {
  OutageRepository._(this._prefs);
  final SharedPreferences _prefs;
  static const _k = 'outage_reports_v1';

  static Future<OutageRepository> create() async =>
      OutageRepository._(await SharedPreferences.getInstance());

  static const baghdadAreas = [
    'الكرادة',
    'المنصور',
    'الأعظمية',
    'الكاظمية',
    'الدورة',
    'الزعفرانية',
    'الشعلة',
    'حي الجامعة',
    'الحرية',
    'الغزالية',
    'البياع',
    'الرصافة',
    'الكريعات',
    'أبو غريب',
    'مدينة الصدر',
    'الشعب',
    'البلديات',
    'السلام',
    'الشواكة',
    'بغداد — أخرى',
  ];

  List<OutageReport> loadAll() {
    final raw = _prefs.getString(_k);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => OutageReport.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      AppLogger.error(
          'OutageRepo', 'corrupt outage data — resetting', e, st);
      _prefs.remove(_k);
      return [];
    }
  }

  Future<void> addReport(OutageReport r) async {
    final list = loadAll()..insert(0, r);
    // أبقِ آخر 500 تقرير
    if (list.length > 500) list.removeRange(500, list.length);
    await _prefs.setString(
        _k, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  List<AreaOutageSummary> summaries({Duration window = const Duration(hours: 24)}) {
    final cutoff = DateTime.now().subtract(window);
    final recent = loadAll().where((r) => r.reportedAt.isAfter(cutoff));
    final byArea = <String, List<OutageReport>>{};
    for (final r in recent) {
      byArea.putIfAbsent(r.area, () => []).add(r);
    }
    return byArea.entries.map((e) {
      final reports = e.value;
      final avg = reports.fold(0.0, (s, r) => s + r.nationalHours) /
          reports.length;
      final genOk =
          reports.where((r) => r.generatorOk).length / reports.length;
      return AreaOutageSummary(
        area: e.key,
        avgNationalHours: avg,
        reportCount: reports.length,
        lastUpdated: reports
            .map((r) => r.reportedAt)
            .reduce((a, b) => a.isAfter(b) ? a : b),
        generatorOkRatio: genOk,
      );
    }).toList()
      ..sort((a, b) => b.reportCount.compareTo(a.reportCount));
  }
}
