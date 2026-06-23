import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/logger.dart';
import '../../data/directory_repository.dart';
import '../../domain/listing.dart';

enum DirectoryTab { listings, technicians }

class DirectoryState {
  const DirectoryState({
    this.tab = DirectoryTab.listings,
    this.category,
    this.query = '',
    this.loading = true,
    this.listings = const [],
    this.technicians = const [],
    this.errorMessage,
  });

  final DirectoryTab tab;
  final BusinessCategory? category;
  final String query;
  final bool loading;
  final List<Listing> listings;
  final List<Technician> technicians;
  final String? errorMessage;

  DirectoryState copyWith({
    DirectoryTab? tab,
    BusinessCategory? category,
    bool clearCategory = false,
    String? query,
    bool? loading,
    List<Listing>? listings,
    List<Technician>? technicians,
    String? errorMessage,
    bool clearError = false,
  }) =>
      DirectoryState(
        tab: tab ?? this.tab,
        category: clearCategory ? null : (category ?? this.category),
        query: query ?? this.query,
        loading: loading ?? this.loading,
        listings: listings ?? this.listings,
        technicians: technicians ?? this.technicians,
        errorMessage:
            clearError ? null : (errorMessage ?? this.errorMessage),
      );
}

class DirectoryCubit extends Cubit<DirectoryState> {
  DirectoryCubit(this._repo) : super(const DirectoryState()) {
    refresh();
  }

  final DirectoryRepository _repo;

  void setTab(DirectoryTab t) {
    emit(state.copyWith(tab: t));
    refresh();
  }

  void setCategory(BusinessCategory? c) {
    emit(c == null
        ? state.copyWith(clearCategory: true)
        : state.copyWith(category: c));
    refresh();
  }

  void setQuery(String q) {
    emit(state.copyWith(query: q));
    refresh();
  }

  Future<void> refresh() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      if (state.tab == DirectoryTab.listings) {
        final r = await _repo.listings(
            category: state.category, query: state.query);
        emit(state.copyWith(listings: r, loading: false));
      } else {
        final r = await _repo.technicians(
            specialty: state.category, query: state.query);
        emit(state.copyWith(technicians: r, loading: false));
      }
    } catch (e, st) {
      AppLogger.error('DirectoryCubit', 'refresh failed', e, st);
      emit(state.copyWith(
        loading: false,
        errorMessage: 'تعذر تحميل الدليل — حاول مجدداً',
      ));
    }
  }
}
