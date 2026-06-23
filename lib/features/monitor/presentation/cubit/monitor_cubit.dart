import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/logger.dart';
import '../../data/inverter_source.dart';
import '../../domain/telemetry.dart';

enum MonitorStatus { disconnected, connecting, live, error }

class MonitorState extends Equatable {
  const MonitorState({
    this.status = MonitorStatus.disconnected,
    this.sourceLabel = '',
    this.telemetry,
    this.history = const [],
    this.errorMessage,
  });

  final MonitorStatus status;
  final String sourceLabel;
  final SolarTelemetry? telemetry;
  final List<SolarTelemetry> history; // آخر 60 قراءة للرسم البياني
  final String? errorMessage;

  MonitorState copyWith({
    MonitorStatus? status,
    String? sourceLabel,
    SolarTelemetry? telemetry,
    List<SolarTelemetry>? history,
    String? errorMessage,
  }) =>
      MonitorState(
        status: status ?? this.status,
        sourceLabel: sourceLabel ?? this.sourceLabel,
        telemetry: telemetry ?? this.telemetry,
        history: history ?? this.history,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [status, telemetry, sourceLabel, errorMessage];
}

class MonitorCubit extends Cubit<MonitorState> {
  MonitorCubit() : super(const MonitorState());

  InverterSource? _source;
  Timer? _timer;

  Future<void> connect(InverterSource source) async {
    await disconnect();
    emit(state.copyWith(
        status: MonitorStatus.connecting, sourceLabel: source.label));
    try {
      await source.connect();
      _source = source;
      emit(state.copyWith(status: MonitorStatus.live));
      _timer = Timer.periodic(const Duration(seconds: 3), (_) => _poll());
      await _poll();
    } catch (e, st) {
      AppLogger.error('MonitorCubit', 'connect failed', e, st);
      emit(state.copyWith(
        status: MonitorStatus.error,
        errorMessage: 'تعذر الاتصال: تأكد أن الموبايل والانفرتر على نفس الشبكة '
            'وأن العنوان والمنفذ صحيحان.',
      ));
    }
  }

  Future<void> _poll() async {
    final src = _source;
    if (src == null) return;
    try {
      final t = await src.read();
      final history = [...state.history, t];
      if (history.length > 60) history.removeAt(0);
      emit(state.copyWith(
          status: MonitorStatus.live, telemetry: t, history: history));
    } catch (e, st) {
      AppLogger.error('MonitorCubit', 'polling read failed', e, st);
      emit(state.copyWith(
        status: MonitorStatus.error,
        errorMessage: 'انقطعت القراءة من الانفرتر — جارٍ إعادة المحاولة',
      ));
    }
  }

  Future<void> disconnect() async {
    _timer?.cancel();
    _timer = null;
    await _source?.disconnect();
    _source = null;
    if (!isClosed) emit(const MonitorState());
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await _source?.disconnect();
    return super.close();
  }
}
