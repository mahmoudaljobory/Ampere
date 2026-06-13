import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/domain/iraqi_electricity_tariff.dart';
import '../../domain/solar_calculator.dart';

class SolarState {
  const SolarState({
    this.inputs = const SolarInputs(dailyKwh: 15, peakLoadW: 3500),
    this.result,
  });

  final SolarInputs inputs;
  final SolarResult? result;

  SolarState copyWith({SolarInputs? inputs, SolarResult? result, bool clear = false}) =>
      SolarState(
          inputs: inputs ?? this.inputs,
          result: clear ? null : (result ?? this.result));
}

class SolarCubit extends Cubit<SolarState> {
  SolarCubit() : super(const SolarState());
  final _calc = SolarCalculator();

  void update(SolarInputs i) => emit(state.copyWith(inputs: i, clear: true));

  void calculate({
    double ampPrice = 12000,
    double monthlyNationalKwh = 750,
  }) {
    final kwhPrice = IraqiElectricityTariff.effectiveRate(monthlyNationalKwh);
    emit(state.copyWith(
        result: _calc.calculate(state.inputs,
            generatorAmpPriceIqd: ampPrice,
            nationalKwhPriceIqd: kwhPrice)));
  }
}
