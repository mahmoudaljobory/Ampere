import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/logger.dart';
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
    try {
      final ok = await _repo.verifyPattern(pattern);
      if (ok) _load();
      return ok;
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'loginWithPattern failed', e, st);
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _repo.logout();
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'logout failed', e, st);
    }
    emit(state.copyWith(isAuthenticated: false, clearSession: true));
  }

  Future<void> setFeature(AppFeature feature, bool enabled) async {
    final previous = state;
    final flags = Map<String, bool>.from(state.featureFlags);
    flags[feature.key] = enabled;
    emit(state.copyWith(featureFlags: flags));
    try {
      await _repo.saveFeatureFlags(flags);
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'setFeature save failed', e, st);
      emit(previous);
    }
  }

  Future<void> setAllFeatures(bool enabled) async {
    final previous = state;
    final flags = {for (final f in AppFeature.values) f.key: enabled};
    emit(state.copyWith(featureFlags: flags));
    try {
      await _repo.saveFeatureFlags(flags);
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'setAllFeatures save failed', e, st);
      emit(previous);
    }
  }

  // ——— بنرات ———

  Future<void> addBanner(PromoBanner banner) async {
    final previous = state;
    final list = [...state.banners, banner];
    emit(state.copyWith(banners: list));
    try {
      await _repo.saveBanners(list);
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'addBanner save failed', e, st);
      emit(previous);
    }
  }

  Future<void> updateBanner(PromoBanner banner) async {
    final previous = state;
    final list = state.banners
        .map((b) => b.id == banner.id ? banner : b)
        .toList();
    emit(state.copyWith(banners: list));
    try {
      await _repo.saveBanners(list);
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'updateBanner save failed', e, st);
      emit(previous);
    }
  }

  Future<void> removeBanner(String id) async {
    final previous = state;
    final list = state.banners.where((b) => b.id != id).toList();
    emit(state.copyWith(banners: list));
    try {
      await _repo.saveBanners(list);
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'removeBanner save failed', e, st);
      emit(previous);
    }
  }

  // ——— إعلانات ———

  Future<void> addAnnouncement(PromoAnnouncement item) async {
    final previous = state;
    final list = [...state.announcements, item];
    emit(state.copyWith(announcements: list));
    try {
      await _repo.saveAnnouncements(list);
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'addAnnouncement save failed', e, st);
      emit(previous);
    }
  }

  Future<void> updateAnnouncement(PromoAnnouncement item) async {
    final previous = state;
    final list = state.announcements
        .map((a) => a.id == item.id ? item : a)
        .toList();
    emit(state.copyWith(announcements: list));
    try {
      await _repo.saveAnnouncements(list);
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'updateAnnouncement save failed', e, st);
      emit(previous);
    }
  }

  Future<void> removeAnnouncement(String id) async {
    final previous = state;
    final list = state.announcements.where((a) => a.id != id).toList();
    emit(state.copyWith(announcements: list));
    try {
      await _repo.saveAnnouncements(list);
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'removeAnnouncement save failed', e, st);
      emit(previous);
    }
  }

  // ——— دليل ———

  List<Listing> get listings => _repo.loadListings();

  List<Technician> get technicians => _repo.loadTechnicians();

  Future<void> saveListing(Listing listing) async {
    try {
      await _repo.upsertListing(listing);
      emit(state.copyWith());
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'saveListing failed', e, st);
    }
  }

  Future<void> deleteListing(String id) async {
    try {
      await _repo.deleteListing(id);
      emit(state.copyWith());
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'deleteListing failed', e, st);
    }
  }

  Future<void> saveTechnician(Technician tech) async {
    try {
      await _repo.upsertTechnician(tech);
      emit(state.copyWith());
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'saveTechnician failed', e, st);
    }
  }

  Future<void> deleteTechnician(String id) async {
    try {
      await _repo.deleteTechnician(id);
      emit(state.copyWith());
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'deleteTechnician failed', e, st);
    }
  }

  Future<void> setListingVerified(String id, bool value) async {
    final list = _repo.loadListings();
    final i = list.indexWhere((e) => e.id == id);
    if (i < 0) return;
    try {
      await _repo.upsertListing(list[i].copyWith(verified: value));
      emit(state.copyWith());
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'setListingVerified failed', e, st);
    }
  }

  Future<void> setListingFeatured(String id, bool value) async {
    final list = _repo.loadListings();
    final i = list.indexWhere((e) => e.id == id);
    if (i < 0) return;
    try {
      await _repo.upsertListing(list[i].copyWith(featured: value));
      emit(state.copyWith());
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'setListingFeatured failed', e, st);
    }
  }

  Future<void> setListingPriority(String id, int priority) async {
    final list = _repo.loadListings();
    final i = list.indexWhere((e) => e.id == id);
    if (i < 0) return;
    try {
      await _repo.upsertListing(list[i].copyWith(priority: priority));
      emit(state.copyWith());
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'setListingPriority failed', e, st);
    }
  }

  Future<void> setTechnicianVerified(String id, bool value) async {
    final list = _repo.loadTechnicians();
    final i = list.indexWhere((e) => e.id == id);
    if (i < 0) return;
    try {
      await _repo.upsertTechnician(list[i].copyWith(verified: value));
      emit(state.copyWith());
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'setTechnicianVerified failed', e, st);
    }
  }

  Future<void> setTechnicianPriority(String id, int priority) async {
    final list = _repo.loadTechnicians();
    final i = list.indexWhere((e) => e.id == id);
    if (i < 0) return;
    try {
      await _repo.upsertTechnician(list[i].copyWith(priority: priority));
      emit(state.copyWith());
    } catch (e, st) {
      AppLogger.error('AdminCubit', 'setTechnicianPriority failed', e, st);
    }
  }
}
