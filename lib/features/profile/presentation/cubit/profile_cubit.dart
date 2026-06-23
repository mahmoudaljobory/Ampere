import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/logger.dart';
import '../../../ampere/domain/cost_calculator.dart';
import '../../data/profile_repository.dart';
import '../../domain/home_device.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.devices = const [],
    this.nationalAmps = 32,
    this.generatorAmps = 10,
    this.ampPrice = 12000,
    this.nationalHoursPerDay = 12,
  });

  final List<HomeDevice> devices;
  final double nationalAmps;
  final double generatorAmps;
  final double ampPrice;
  final double nationalHoursPerDay;

  double get totalLoadAmps =>
      devices.fold(0.0, (sum, d) => sum + d.totalAmps);
  double get totalMonthlyKwh =>
      devices.fold(0.0, (sum, d) => sum + d.monthlyKwh);
  double get nationalUsage =>
      nationalAmps == 0 ? 0 : (totalLoadAmps / nationalAmps).clamp(0, 2);
  bool get overGenerator => totalLoadAmps > generatorAmps;
  bool get nearNationalLimit => totalLoadAmps > nationalAmps * 0.8;
  double get generatorMonthlyCost => generatorAmps * ampPrice;

  double get nationalMonthlyCost => CostCalculator.householdNationalBill(
        totalMonthlyKwh: totalMonthlyKwh,
        settings: EnergySettings(
          nationalHoursPerDay: nationalHoursPerDay,
          generatorPricePerAmp: ampPrice,
        ),
      );

  double get totalMonthlyCost =>
      nationalMonthlyCost + generatorMonthlyCost;

  ProfileState copyWith({
    List<HomeDevice>? devices,
    double? nationalAmps,
    double? generatorAmps,
    double? ampPrice,
    double? nationalHoursPerDay,
  }) =>
      ProfileState(
        devices: devices ?? this.devices,
        nationalAmps: nationalAmps ?? this.nationalAmps,
        generatorAmps: generatorAmps ?? this.generatorAmps,
        ampPrice: ampPrice ?? this.ampPrice,
        nationalHoursPerDay:
            nationalHoursPerDay ?? this.nationalHoursPerDay,
      );

  @override
  List<Object?> get props => [
        devices,
        nationalAmps,
        generatorAmps,
        ampPrice,
        nationalHoursPerDay,
      ];
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repo) : super(const ProfileState());
  final ProfileRepository _repo;

  void load() => emit(ProfileState(
        devices: _repo.loadDevices(),
        nationalAmps: _repo.nationalAmps,
        generatorAmps: _repo.generatorAmps,
        ampPrice: _repo.ampPrice,
        nationalHoursPerDay: _repo.nationalHoursPerDay,
      ));

  Future<void> addDevice(HomeDevice d) async {
    final previous = state;
    final list = [...state.devices];
    final i = list.indexWhere((e) => e.deviceId == d.deviceId);
    if (i >= 0) {
      list[i] = list[i].copyWith(quantity: list[i].quantity + 1);
    } else {
      list.add(d);
    }
    emit(state.copyWith(devices: list));
    try {
      await _repo.saveDevices(list);
    } catch (e, st) {
      AppLogger.error('ProfileCubit', 'save failed after addDevice', e, st);
      emit(previous);
    }
  }

  Future<void> removeDevice(String deviceId) async {
    final previous = state;
    final list = state.devices.where((e) => e.deviceId != deviceId).toList();
    emit(state.copyWith(devices: list));
    try {
      await _repo.saveDevices(list);
    } catch (e, st) {
      AppLogger.error('ProfileCubit', 'save failed after removeDevice', e, st);
      emit(previous);
    }
  }

  Future<void> changeQuantity(String deviceId, int qty) async {
    if (qty <= 0) return removeDevice(deviceId);
    final previous = state;
    final list = state.devices
        .map((e) => e.deviceId == deviceId ? e.copyWith(quantity: qty) : e)
        .toList();
    emit(state.copyWith(devices: list));
    try {
      await _repo.saveDevices(list);
    } catch (e, st) {
      AppLogger.error(
          'ProfileCubit', 'save failed after changeQuantity', e, st);
      emit(previous);
    }
  }

  Future<void> setCapacity({
    required double national,
    required double generator,
    required double ampPrice,
    required double nationalHours,
  }) async {
    final previous = state;
    emit(state.copyWith(
        nationalAmps: national,
        generatorAmps: generator,
        ampPrice: ampPrice,
        nationalHoursPerDay: nationalHours));
    try {
      await _repo.saveCapacity(
          national: national,
          generator: generator,
          ampPrice: ampPrice,
          nationalHours: nationalHours);
    } catch (e, st) {
      AppLogger.error('ProfileCubit', 'save failed after setCapacity', e, st);
      emit(previous);
    }
  }
}
