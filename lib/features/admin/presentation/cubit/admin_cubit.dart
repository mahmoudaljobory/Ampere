import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../directory/domain/listing.dart';
import '../../data/admin_repository.dart';
import '../../domain/admin_models.dart';

class AdminCubit extends Cubit<AdminState> {
  AdminCubit(this._repo) : super(const AdminState()) {
    _load();
  }

  final AdminRepository _repo;

  void _load() {
    emit(state.copyWith(
      isAuthenticated: _repo.hasValidSession,
      featureFlags: _repo.loadFeatureFlags(),
      banners: _repo.loadBanners(),
      announcements: _repo.loadAnnouncements(),
      sessionExpiresAt: _repo.hasValidSession
          ? DateTime.now().add(const Duration(hours: 4))
          : null,
    ));
  }

  Future<bool> loginWithPattern(List<int> pattern) async {
    final ok = await _repo.verifyPattern(pattern);
    if (ok) _load();
    return ok;
  }

  Future<void> logout() async {
    await _repo.logout();
    emit(state.copyWith(isAuthenticated: false, clearSession: true));
  }

  Future<void> setFeature(AppFeature feature, bool enabled) async {
    final flags = Map<String, bool>.from(state.featureFlags);
    flags[feature.key] = enabled;
    await _repo.saveFeatureFlags(flags);
    emit(state.copyWith(featureFlags: flags));
  }

  Future<void> setAllFeatures(bool enabled) async {
    final flags = {for (final f in AppFeature.values) f.key: enabled};
    await _repo.saveFeatureFlags(flags);
    emit(state.copyWith(featureFlags: flags));
  }

  // ——— بنرات ———

  Future<void> addBanner(PromoBanner banner) async {
    final list = [...state.banners, banner];
    await _repo.saveBanners(list);
    emit(state.copyWith(banners: list));
  }

  Future<void> updateBanner(PromoBanner banner) async {
    final list = state.banners
        .map((b) => b.id == banner.id ? banner : b)
        .toList();
    await _repo.saveBanners(list);
    emit(state.copyWith(banners: list));
  }

  Future<void> removeBanner(String id) async {
    final list = state.banners.where((b) => b.id != id).toList();
    await _repo.saveBanners(list);
    emit(state.copyWith(banners: list));
  }

  // ——— إعلانات ———

  Future<void> addAnnouncement(PromoAnnouncement item) async {
    final list = [...state.announcements, item];
    await _repo.saveAnnouncements(list);
    emit(state.copyWith(announcements: list));
  }

  Future<void> updateAnnouncement(PromoAnnouncement item) async {
    final list = state.announcements
        .map((a) => a.id == item.id ? item : a)
        .toList();
    await _repo.saveAnnouncements(list);
    emit(state.copyWith(announcements: list));
  }

  Future<void> removeAnnouncement(String id) async {
    final list = state.announcements.where((a) => a.id != id).toList();
    await _repo.saveAnnouncements(list);
    emit(state.copyWith(announcements: list));
  }

  // ——— دليل ———

  List<Listing> get listings => _repo.loadListings();

  List<Technician> get technicians => _repo.loadTechnicians();

  Future<void> saveListing(Listing listing) async {
    await _repo.upsertListing(listing);
    emit(state.copyWith()); // إشعار المستمعين
  }

  Future<void> deleteListing(String id) async {
    await _repo.deleteListing(id);
    emit(state.copyWith());
  }

  Future<void> saveTechnician(Technician tech) async {
    await _repo.upsertTechnician(tech);
    emit(state.copyWith());
  }

  Future<void> deleteTechnician(String id) async {
    await _repo.deleteTechnician(id);
    emit(state.copyWith());
  }

  Future<void> setListingVerified(String id, bool value) async {
    final list = _repo.loadListings();
    final i = list.indexWhere((e) => e.id == id);
    if (i < 0) return;
    await _repo.upsertListing(list[i].copyWith(verified: value));
    emit(state.copyWith());
  }

  Future<void> setListingFeatured(String id, bool value) async {
    final list = _repo.loadListings();
    final i = list.indexWhere((e) => e.id == id);
    if (i < 0) return;
    await _repo.upsertListing(list[i].copyWith(featured: value));
    emit(state.copyWith());
  }

  Future<void> setListingPriority(String id, int priority) async {
    final list = _repo.loadListings();
    final i = list.indexWhere((e) => e.id == id);
    if (i < 0) return;
    await _repo.upsertListing(list[i].copyWith(priority: priority));
    emit(state.copyWith());
  }

  Future<void> setTechnicianVerified(String id, bool value) async {
    final list = _repo.loadTechnicians();
    final i = list.indexWhere((e) => e.id == id);
    if (i < 0) return;
    await _repo.upsertTechnician(list[i].copyWith(verified: value));
    emit(state.copyWith());
  }

  Future<void> setTechnicianPriority(String id, int priority) async {
    final list = _repo.loadTechnicians();
    final i = list.indexWhere((e) => e.id == id);
    if (i < 0) return;
    await _repo.upsertTechnician(list[i].copyWith(priority: priority));
    emit(state.copyWith());
  }
}
