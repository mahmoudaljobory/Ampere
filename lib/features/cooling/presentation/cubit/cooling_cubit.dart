import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/cooling_calculator.dart';

class CoolingState {
  const CoolingState({this.specs = const RoomSpecs(lengthM: 4, widthM: 4), this.result});
  final RoomSpecs specs;
  final CoolingResult? result;

  CoolingState copyWith({RoomSpecs? specs, CoolingResult? result, bool clearResult = false}) =>
      CoolingState(specs: specs ?? this.specs, result: clearResult ? null : (result ?? this.result));
}

class CoolingCubit extends Cubit<CoolingState> {
  CoolingCubit() : super(const CoolingState());
  final _calc = CoolingCalculator();

  void update(RoomSpecs specs) => emit(state.copyWith(specs: specs, clearResult: true));

  void calculate() => emit(state.copyWith(result: _calc.calculate(state.specs)));
}
