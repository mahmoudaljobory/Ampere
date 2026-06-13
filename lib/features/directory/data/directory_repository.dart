import 'dart:math';

import '../../admin/data/admin_repository.dart';
import '../domain/listing.dart';

/// مستودع دليل المعارض والفنيين — يقرأ من بيانات الأدمن.
class DirectoryRepository {
  DirectoryRepository(this._admin);
  final AdminRepository _admin;

  Future<List<Listing>> listings({
    BusinessCategory? category,
    String query = '',
    double? userLat,
    double? userLng,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    var result = _admin.loadListings().where((l) {
      if (category != null && l.category != category) return false;
      if (query.trim().isEmpty) return true;
      final q = query.trim().toLowerCase();
      return l.name.toLowerCase().contains(q) ||
          l.brands.any((b) => b.toLowerCase().contains(q)) ||
          l.address.toLowerCase().contains(q);
    }).toList();

    result.sort((a, b) {
      if (a.priority != b.priority) return b.priority.compareTo(a.priority);
      if (a.featured != b.featured) return a.featured ? -1 : 1;
      if (a.verified != b.verified) return a.verified ? -1 : 1;
      return b.avgRating.compareTo(a.avgRating);
    });

    if (userLat != null && userLng != null) {
      result = [...result]
        ..sort((a, b) {
          if (a.priority != b.priority) return b.priority.compareTo(a.priority);
          if (a.featured != b.featured) return a.featured ? -1 : 1;
          final da = _distanceKm(userLat, userLng, a.latitude, a.longitude);
          final db = _distanceKm(userLat, userLng, b.latitude, b.longitude);
          return da.compareTo(db);
        });
    }
    return result;
  }

  Future<List<Technician>> technicians({
    BusinessCategory? specialty,
    String query = '',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    var result = _admin.loadTechnicians().where((t) {
      if (specialty != null && t.specialty != specialty) return false;
      if (query.trim().isEmpty) return true;
      final q = query.trim().toLowerCase();
      return t.name.toLowerCase().contains(q) ||
          t.areas.any((a) => a.toLowerCase().contains(q));
    }).toList();

    result.sort((a, b) {
      if (a.priority != b.priority) return b.priority.compareTo(a.priority);
      if (a.verified != b.verified) return a.verified ? -1 : 1;
      return b.avgRating.compareTo(a.avgRating);
    });
    return result;
  }

  double distanceKm(double lat1, double lng1, double lat2, double lng2) =>
      _distanceKm(lat1, lng1, lat2, lng2);

  double _distanceKm(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371.0;
    final dLat = _deg2rad(lat2 - lat1);
    final dLng = _deg2rad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  double _deg2rad(double deg) => deg * pi / 180;
}
