import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/utils/logger.dart';
import '../../directory/data/seed_data.dart';
import '../../directory/domain/listing.dart';
import '../domain/admin_models.dart';

/// مستودع الأدمن — يتحكم بكل بيانات التطبيق القابلة للتعديل.
class AdminRepository {
  AdminRepository._(this._prefs);
  final SharedPreferences _prefs;

  static const _kPattern = 'admin_pattern';
  static const _kSession = 'admin_session_exp';
  static const _kFlags = 'admin_feature_flags';
  static const _kBanners = 'admin_banners';
  static const _kAnnouncements = 'admin_announcements';
  static const _kListings = 'admin_listings';
  static const _kTechnicians = 'admin_technicians';

  static Future<AdminRepository> create() async {
    final repo = AdminRepository._(await SharedPreferences.getInstance());
    await repo._ensureDefaults();
    return repo;
  }

  Future<void> _ensureDefaults() async {
    if (!_prefs.containsKey(_kPattern)) {
      await _prefs.setString(_kPattern, _encodePattern(kDefaultAdminPattern));
    }
    if (!_prefs.containsKey(_kListings)) {
      await saveListings(seedListings);
    }
    if (!_prefs.containsKey(_kTechnicians)) {
      await saveTechnicians(seedTechnicians);
    }
    if (!_prefs.containsKey(_kFlags)) {
      final flags = {for (final f in AppFeature.values) f.key: true};
      await _prefs.setString(_kFlags, jsonEncode(flags));
    }
    if (!_prefs.containsKey(_kBanners)) {
      await saveBanners(const [
        PromoBanner(
          id: 'welcome',
          title: 'أمبير — مستشارك الذكي للطاقة',
          subtitle: 'احسب تبريدك وأمبيرك ومنظومتك الشمسية بدقة',
          placements: ['global', 'cooling'],
          priority: 10,
        ),
      ]);
    }
    if (!_prefs.containsKey(_kAnnouncements)) {
      await saveAnnouncements(const [
        PromoAnnouncement(
          id: 'a1',
          title: 'دليل المعارض الموثّقة',
          body: 'المعارض ذات الشارة الزرقاء اشتركت في برنامج الظهور — تقييماتها محفوظة ولا تُحذف.',
          priority: 5,
        ),
      ]);
    }
  }

  // ——— المصادقة ———

  bool get hasValidSession {
    final exp = _prefs.getInt(_kSession);
    if (exp == null) return false;
    return DateTime.now().millisecondsSinceEpoch < exp;
  }

  Future<bool> verifyPattern(List<int> pattern) async {
    final stored = _prefs.getString(_kPattern);
    if (stored == null) return false;
    if (_encodePattern(pattern) != stored) return false;
    final exp = DateTime.now().add(const Duration(hours: 4));
    await _prefs.setInt(_kSession, exp.millisecondsSinceEpoch);
    return true;
  }

  Future<void> logout() => _prefs.remove(_kSession);

  Future<void> changePattern(List<int> pattern) =>
      _prefs.setString(_kPattern, _encodePattern(pattern));

  String _encodePattern(List<int> p) => p.join('-');

  // ——— أعلام الميزات ———

  Map<String, bool> loadFeatureFlags() {
    final raw = _prefs.getString(_kFlags);
    if (raw == null) {
      return {for (final f in AppFeature.values) f.key: true};
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map.map((k, v) => MapEntry(k, v as bool));
    } catch (e, st) {
      AppLogger.error('AdminRepo', 'corrupt feature flags — resetting', e, st);
      _prefs.remove(_kFlags);
      return {for (final f in AppFeature.values) f.key: true};
    }
  }

  Future<void> saveFeatureFlags(Map<String, bool> flags) =>
      _prefs.setString(_kFlags, jsonEncode(flags));

  bool isFeatureEnabled(AppFeature f) =>
      loadFeatureFlags()[f.key] ?? true;

  // ——— البنرات والإعلانات ———

  List<PromoBanner> loadBanners() => _decodeList(
        _prefs.getString(_kBanners),
        (j) => PromoBanner.fromJson(j),
        debugLabel: 'banners',
      );

  Future<void> saveBanners(List<PromoBanner> items) => _prefs.setString(
        _kBanners,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );

  List<PromoAnnouncement> loadAnnouncements() => _decodeList(
        _prefs.getString(_kAnnouncements),
        (j) => PromoAnnouncement.fromJson(j),
        debugLabel: 'announcements',
      );

  Future<void> saveAnnouncements(List<PromoAnnouncement> items) =>
      _prefs.setString(
        _kAnnouncements,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );

  // ——— الدليل ———

  List<Listing> loadListings() => _decodeList(
        _prefs.getString(_kListings),
        (j) => Listing.fromJson(j),
        debugLabel: 'listings',
      );

  Future<void> saveListings(List<Listing> items) => _prefs.setString(
        _kListings,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );

  List<Technician> loadTechnicians() => _decodeList(
        _prefs.getString(_kTechnicians),
        (j) => Technician.fromJson(j),
        debugLabel: 'technicians',
      );

  Future<void> saveTechnicians(List<Technician> items) => _prefs.setString(
        _kTechnicians,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );

  Future<void> upsertListing(Listing listing) async {
    final list = loadListings();
    final i = list.indexWhere((e) => e.id == listing.id);
    if (i >= 0) {
      list[i] = listing;
    } else {
      list.add(listing);
    }
    await saveListings(list);
  }

  Future<void> deleteListing(String id) async {
    final list = loadListings()..removeWhere((e) => e.id == id);
    await saveListings(list);
  }

  Future<void> upsertTechnician(Technician tech) async {
    final list = loadTechnicians();
    final i = list.indexWhere((e) => e.id == tech.id);
    if (i >= 0) {
      list[i] = tech;
    } else {
      list.add(tech);
    }
    await saveTechnicians(list);
  }

  Future<void> deleteTechnician(String id) async {
    final list = loadTechnicians()..removeWhere((e) => e.id == id);
    await saveTechnicians(list);
  }

  List<T> _decodeList<T>(
    String? raw,
    T Function(Map<String, dynamic>) fromJson, {
    String debugLabel = 'list',
  }) {
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => fromJson(e as Map<String, dynamic>)).toList();
    } catch (e, st) {
      AppLogger.error(
          'AdminRepo', 'corrupt $debugLabel data — returning empty', e, st);
      return [];
    }
  }
}
