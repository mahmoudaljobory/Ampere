import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../data/inverter_source.dart';
import '../domain/telemetry.dart';
import 'cubit/monitor_cubit.dart';

/// لوحة المراقبة المباشرة لمنظومة الطاقة الشمسية.
class MonitorView extends StatelessWidget {
  const MonitorView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MonitorCubit, MonitorState>(
      builder: (context, state) {
        return switch (state.status) {
          MonitorStatus.disconnected => const _ConnectPrompt(),
          MonitorStatus.connecting => const Center(
              child: CircularProgressIndicator(color: AmpereColors.charge)),
          MonitorStatus.error => _ErrorView(message: state.errorMessage ?? ''),
          MonitorStatus.live => _Dashboard(state: state),
        };
      },
    );
  }
}

class _ConnectPrompt extends StatelessWidget {
  const _ConnectPrompt();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.wifi_tethering, size: 72, color: AmpereColors.charge),
          const SizedBox(height: 16),
          Text('اربط منظومتك بأمبير',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            'راقب الإنتاج والبطارية والأحمال لحظة بلحظة.\n'
            'يدعم الانفرترات ذات الواي فاي المدمج أو عبر محوّل RS485→WiFi '
            'بمنفذ المودبس — متوفر بالأسواق بسعر بسيط.',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AmpereColors.darkMuted),
          ),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: () => _openConnectSheet(context),
            icon: const Icon(Icons.settings_ethernet),
            label: const Text('ربط عبر الشبكة المحلية'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () =>
                context.read<MonitorCubit>().connect(DemoSource()),
            icon: const Icon(Icons.play_circle_outline),
            label: const Text('جرّب الوضع التجريبي'),
          ),
        ],
      ),
    );
  }

  void _openConnectSheet(BuildContext context) {
    final host = TextEditingController(text: '192.168.1.');
    final port = TextEditingController(text: '502');
    final unit = TextEditingController(text: '1');
    RegisterMap map = RegisterMap.deyeLv;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: StatefulBuilder(
          builder: (ctx, setSheet) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('بيانات الاتصال (Modbus TCP)',
                  style: Theme.of(ctx)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              DropdownButtonFormField<RegisterMap>(
                value: map,
                decoration: const InputDecoration(labelText: 'نوع الانفرتر'),
                items: RegisterMap.presets
                    .map((m) =>
                        DropdownMenuItem(value: m, child: Text(m.name)))
                    .toList(),
                onChanged: (v) => setSheet(() => map = v!),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: host,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'عنوان IP للانفرتر/المحوّل'),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: port,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'المنفذ'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: unit,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Unit ID'),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  context.read<MonitorCubit>().connect(ModbusTcpSource(
                        host: host.text.trim(),
                        port: int.tryParse(port.text) ?? 502,
                        unitId: int.tryParse(unit.text) ?? 1,
                        map: map,
                      ));
                  Navigator.pop(ctx);
                },
                child: const Text('اتصل'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 64, color: AmpereColors.overload),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.read<MonitorCubit>().disconnect(),
              child: const Text('عودة لخيارات الربط'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.state});
  final MonitorState state;

  @override
  Widget build(BuildContext context) {
    final t = state.telemetry;
    if (t == null) return const SizedBox.shrink();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Row(children: [
          const Icon(Icons.circle, size: 10, color: AmpereColors.charge),
          const SizedBox(width: 6),
          Expanded(
            child: Text(state.sourceLabel,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AmpereColors.darkMuted)),
          ),
          TextButton(
            onPressed: () => context.read<MonitorCubit>().disconnect(),
            child: const Text('قطع'),
          ),
        ]),
        _EnergyFlow(t: t),
        const SizedBox(height: 8),
        if (t.socCritical)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AmpereColors.overload.withOpacity(.12),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: AmpereColors.overload.withOpacity(.5)),
            ),
            child: const Row(children: [
              Icon(Icons.battery_alert, color: AmpereColors.overload),
              SizedBox(width: 10),
              Expanded(
                  child: Text(
                      'البطارية واطئة — خفف الأحمال أو شغّل مصدراً بديلاً')),
            ]),
          ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
              child: _MetricCard(
                  icon: Icons.wb_sunny,
                  label: 'إنتاج الشمس',
                  value: '${(t.pvPowerW / 1000).toStringAsFixed(2)} كيلوواط',
                  color: AmpereColors.warn)),
          const SizedBox(width: 10),
          Expanded(
              child: _MetricCard(
                  icon: Icons.electric_bolt,
                  label: 'حمل البيت',
                  value: '${(t.loadPowerW / 1000).toStringAsFixed(2)} كيلوواط',
                  color: AmpereColors.volt)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: _MetricCard(
                  icon: t.batteryCharging
                      ? Icons.battery_charging_full
                      : Icons.battery_std,
                  label: t.batteryCharging
                      ? 'شحن البطارية'
                      : t.batteryDischarging
                          ? 'تفريغ البطارية'
                          : 'البطارية ساكنة',
                  value:
                      '${(t.batteryPowerW.abs() / 1000).toStringAsFixed(2)} كيلوواط',
                  color: AmpereColors.charge)),
          const SizedBox(width: 10),
          Expanded(
              child: _MetricCard(
                  icon: Icons.power,
                  label: 'سحب الشبكة',
                  value: '${(t.gridPowerW / 1000).toStringAsFixed(2)} كيلوواط',
                  color: t.usingGrid
                      ? AmpereColors.overload
                      : AmpereColors.darkMuted)),
        ]),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Row(children: [
                const Text('شحنة البطارية'),
                const Spacer(),
                Text('${t.batterySocPercent.round()}%',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                        color: t.socCritical
                            ? AmpereColors.overload
                            : AmpereColors.charge)),
              ]),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: t.batterySocPercent / 100),
                  duration: const Duration(milliseconds: 500),
                  builder: (_, v, __) => LinearProgressIndicator(
                    value: v,
                    minHeight: 14,
                    backgroundColor: AmpereColors.charge.withOpacity(.12),
                    color: t.socCritical
                        ? AmpereColors.overload
                        : AmpereColors.charge,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                const Text('اكتفاؤك الذاتي الآن'),
                const Spacer(),
                Text('${(t.selfSufficiency * 100).round()}% من الشمس والبطارية',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AmpereColors.volt)),
              ]),
            ]),
          ),
        ),
      ],
    );
  }
}

/// مخطط تدفق الطاقة الحي — العنصر التوقيعي لقسم المراقبة.
class _EnergyFlow extends StatelessWidget {
  const _EnergyFlow({required this.t});
  final SolarTelemetry t;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _node(Icons.wb_sunny, 'شمس', t.pvPowerW > 50, AmpereColors.warn),
            _arrow(t.pvPowerW > 50),
            _node(Icons.home, 'بيتك', true, AmpereColors.volt),
            _arrow(t.batteryDischarging || t.batteryCharging,
                reverse: t.batteryCharging),
            _node(
                Icons.battery_std,
                'بطارية',
                t.batteryCharging || t.batteryDischarging,
                AmpereColors.charge),
          ],
        ),
      ),
    );
  }

  Widget _node(IconData icon, String label, bool active, Color color) =>
      Column(children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(active ? .18 : .06),
            boxShadow: active
                ? [BoxShadow(color: color.withOpacity(.45), blurRadius: 18)]
                : null,
          ),
          child: Icon(icon,
              color: active ? color : color.withOpacity(.35), size: 30),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ]);

  Widget _arrow(bool active, {bool reverse = false}) => Icon(
        reverse ? Icons.arrow_back : Icons.arrow_forward,
        // RTL: الاتجاهات تنعكس تلقائياً مع Directionality
        color: active
            ? AmpereColors.volt
            : AmpereColors.darkMuted.withOpacity(.3),
      );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 2),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      ),
    );
  }
}
