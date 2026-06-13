import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import 'cubit/admin_cubit.dart';
import 'admin_dashboard_screen.dart';
import 'widgets/pattern_lock.dart';

/// بوابة الدخول السري — تُفتح بعد تسلسل التبويبات السري.
class AdminGateScreen extends StatefulWidget {
  const AdminGateScreen({super.key});

  @override
  State<AdminGateScreen> createState() => _AdminGateScreenState();
}

class _AdminGateScreenState extends State<AdminGateScreen>
    with SingleTickerProviderStateMixin {
  bool _shaking = false;
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF010F12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('⚡ بوابة أمبير'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            FadeTransition(
              opacity: Tween(begin: .5, end: 1.0).animate(_pulse),
              child: const Icon(Icons.admin_panel_settings,
                  size: 56, color: AmpereColors.volt),
            ),
            const SizedBox(height: 12),
            Text(
              'ارسم رمز البرق للدخول',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'من أعلى اليسار → اليمين → الأسفل → اليسار → المركز\n(تسلسل التبويبات السري يفتح هذه البوابة)',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AmpereColors.darkMuted),
            ),
            const SizedBox(height: 32),
            Expanded(
              child: AnimatedSlide(
                offset: _shaking ? const Offset(.04, 0) : Offset.zero,
                duration: const Duration(milliseconds: 80),
                child: PatternLock(
                  onComplete: (pattern) async {
                    final cubit = context.read<AdminCubit>();
                    final ok = await cubit.loginWithPattern(pattern);
                    if (!mounted) return;
                    if (ok) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: cubit,
                            child: const AdminDashboardScreen(),
                          ),
                        ),
                      );
                    } else {
                      setState(() => _shaking = true);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('رمز غير صحيح — حاول مجدداً'),
                          backgroundColor: AmpereColors.overload,
                        ),
                      );
                      await Future<void>.delayed(
                          const Duration(milliseconds: 300));
                      if (mounted) setState(() => _shaking = false);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
