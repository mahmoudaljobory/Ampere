import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/admin_models.dart';
import '../presentation/admin_dashboard_screen.dart';
import '../presentation/admin_gate_screen.dart';
import '../presentation/cubit/admin_cubit.dart';

/// يتتبع تسلسل التبويبات السري ويفتح بوابة الأدمن.
class SecretAdminEntry {
  SecretAdminEntry();

  final List<int> _sequence = [];
  DateTime? _lastTap;

  void onTabSelected(BuildContext context, int index) {
    final now = DateTime.now();
    if (_lastTap != null &&
        now.difference(_lastTap!) > const Duration(seconds: 8)) {
      _sequence.clear();
    }
    _lastTap = now;
    _sequence.add(index);

    // أبقِ آخر N ضغطات فقط
    if (_sequence.length > kSecretTabSequence.length) {
      _sequence.removeAt(0);
    }

    if (_listEquals(_sequence, kSecretTabSequence)) {
      _sequence.clear();
      _openGate(context);
    }
  }

  void _openGate(BuildContext context) {
    final cubit = context.read<AdminCubit>();
    if (cubit.state.isAuthenticated) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: cubit,
            child: const AdminDashboardScreen(),
          ),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: cubit,
            child: const AdminGateScreen(),
          ),
        ),
      );
    }
  }

  bool _listEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
