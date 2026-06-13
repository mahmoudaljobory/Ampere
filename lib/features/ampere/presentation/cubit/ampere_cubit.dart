import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/device_catalog.dart';
import '../../domain/cost_calculator.dart';
import '../../domain/device.dart';

class AmpereState {
  const AmpereState({
    this.selected,
    this.hoursPerDay = 8,
    this.settings = const EnergySettings(),
    this.result,
  });

  final Device? selected;
  final double hoursPerDay;
  final EnergySettings settings;
  final DeviceCostResult? result;

  AmpereState copyWith({
    Device? selected,
    double? hoursPerDay,
    EnergySettings? settings,
    DeviceCostResult? result,
    bool clearResult = false,
  }) =>
      AmpereState(
        selected: selected ?? this.selected,
        hoursPerDay: hoursPerDay ?? this.hoursPerDay,
        settings: settings ?? this.settings,
        result: clearResult ? null : (result ?? this.result),
      );
}

class AmpereCubit extends Cubit<AmpereState> {
  AmpereCubit() : super(const AmpereState());
  final _calc = CostCalculator();

  List<Device> get catalog => deviceCatalog;

  void selectDevice(Device d) => emit(state.copyWith(selected: d, clearResult: true));
  void setHours(double h) => emit(state.copyWith(hoursPerDay: h, clearResult: true));
  void setSettings(EnergySettings s) => emit(state.copyWith(settings: s, clearResult: true));

  void calculate() {
    final d = state.selected;
    if (d == null) return;
    emit(state.copyWith(
      result: _calc.forDevice(d, hoursPerDay: state.hoursPerDay, settings: state.settings),
    ));
  }
}
