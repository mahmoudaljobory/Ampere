import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../ampere/data/device_catalog.dart';
import '../../ampere/domain/device.dart';
import '../../report/presentation/report_card.dart';
import '../../viral/presentation/viral_hub_screen.dart';
import '../../viral/truth_paper.dart';
import '../domain/home_device.dart';
import 'cubit/profile_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ملف بيتي'),
        actions: [
          IconButton(
            tooltip: 'أدوات أمبير الذكية',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ViralHubScreen()),
            ),
            icon: const Icon(Icons.auto_awesome),
          ),
          IconButton(
            tooltip: 'سعة الخط والاشتراك',
            onPressed: () => _openCapacity(context),
            icon: const Icon(Icons.electrical_services),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'ampere-profile-add-fab',
        backgroundColor: AmpereColors.volt,
        foregroundColor: const Color(0xFF03252B),
        onPressed: () => _addDevice(context),
        icon: const Icon(Icons.add),
        label: const Text('أضف جهازاً'),
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              _LoadGauge(state: state),
              const SizedBox(height: 8),
              if (state.devices.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => shareReportCard(
                    context,
                    TruthPaper.profileTruth(
                      area: 'بغداد',
                      totalAmps: state.totalLoadAmps,
                      nationalAmps: state.nationalAmps,
                      generatorAmps: state.generatorAmps,
                      nationalCost: state.nationalMonthlyCost,
                      generatorCost: state.generatorMonthlyCost,
                      overGenerator: state.overGenerator,
                      nearLimit: state.nearNationalLimit,
                    ),
                  ),
                  icon: const Icon(Icons.share),
                  label: const Text('شارك ورقة الحقيقة'),
                ),
              const SizedBox(height: 8),
              if (state.overGenerator)
                _alert(
                  context,
                  color: AmpereColors.overload,
                  icon: Icons.warning_amber_rounded,
                  text:
                      'حملك الكلي ${state.totalLoadAmps.toStringAsFixed(1)} أمبير يتجاوز اشتراكك بالمولدة (${state.generatorAmps.toStringAsFixed(0)} أمبير) — عند القطع راح يطفي القاطع.',
                )
              else if (state.nearNationalLimit)
                _alert(
                  context,
                  color: AmpereColors.warn,
                  icon: Icons.info_outline,
                  text:
                      'حملك يقترب من سعة قاطع الوطني (${state.nationalAmps.toStringAsFixed(0)} أمبير) — انتبه قبل إضافة أجهزة كبيرة.',
                ),
              const SizedBox(height: 8),
              if (state.devices.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: Column(
                    children: [
                      const Icon(Icons.home_outlined,
                          size: 56, color: AmpereColors.darkMuted),
                      const SizedBox(height: 12),
                      Text(
                        'ابدأ ببناء ملف بيتك:\nأضف أجهزتك لتعرف حملك الكلي وكلفتك الحقيقية.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AmpereColors.darkMuted),
                      ),
                    ],
                  ),
                )
              else
                ...state.devices.map((d) => _DeviceTile(device: d)),
            ],
          );
        },
      ),
    );
  }

  Widget _alert(BuildContext context,
          {required Color color,
          required IconData icon,
          required String text}) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(.5)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 10),
            Expanded(
                child:
                    Text(text, style: Theme.of(context).textTheme.bodySmall)),
          ],
        ),
      );

  void _openCapacity(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    final s = cubit.state;
    final nat = TextEditingController(text: s.nationalAmps.toStringAsFixed(0));
    final gen = TextEditingController(text: s.generatorAmps.toStringAsFixed(0));
    final price = TextEditingController(text: s.ampPrice.toStringAsFixed(0));
    double nationalHours = s.nationalHoursPerDay;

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
            Text('خطك واشتراكك',
                style: Theme.of(ctx)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            TextField(
                controller: nat,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'سعة قاطع الوطني (أمبير)')),
            const SizedBox(height: 12),
            TextField(
                controller: gen,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'اشتراك المولدة (أمبير)')),
            const SizedBox(height: 12),
            TextField(
                controller: price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'سعر الأمبير الشهري (دينار)')),
            const SizedBox(height: 12),
            Text(
                'ساعات تجهيز الوطني: ${nationalHours.toStringAsFixed(0)} ساعة/يوم'),
            Slider(
              value: nationalHours,
              min: 0,
              max: 24,
              divisions: 24,
              onChanged: (v) => setSheet(() => nationalHours = v),
            ),
            const SizedBox(height: 8),
            Text(
              'فاتورة الوطني تُحسب بشرائح وزارة الكهرباء: 10 / 35 / 80 / 120 د.ع لكل كواط·س.',
              style: Theme.of(ctx)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AmpereColors.darkMuted),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                cubit.setCapacity(
                  national: double.tryParse(nat.text) ?? s.nationalAmps,
                  generator: double.tryParse(gen.text) ?? s.generatorAmps,
                  ampPrice: double.tryParse(price.text) ?? s.ampPrice,
                  nationalHours: nationalHours,
                );
                Navigator.pop(ctx);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
        ),
      ),
    );
  }

  void _addDevice(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    final byCategory = <String, List<Device>>{};
    for (final d in deviceCatalog) {
      byCategory.putIfAbsent(d.category, () => []).add(d);
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .75,
        builder: (ctx, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(16),
          children: [
            for (final entry in byCategory.entries) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(entry.key,
                    style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                        color: AmpereColors.volt, fontWeight: FontWeight.w700)),
              ),
              ...entry.value.map((d) => ListTile(
                    title: Text(d.name),
                    trailing: Text('${d.watts.round()} واط'),
                    onTap: () {
                      cubit.addDevice(HomeDevice(
                          deviceId: d.id, name: d.name, watts: d.watts));
                      Navigator.pop(ctx);
                    },
                  )),
            ],
          ],
        ),
      ),
    );
  }
}

/// عداد الحمل — العنصر التوقيعي لهوية «أمبير».
class _LoadGauge extends StatelessWidget {
  const _LoadGauge({required this.state});
  final ProfileState state;

  @override
  Widget build(BuildContext context) {
    final ratio =
        (state.totalLoadAmps / state.nationalAmps).clamp(0.0, 1.0).toDouble();
    final color = state.overGenerator
        ? AmpereColors.overload
        : state.nearNationalLimit
            ? AmpereColors.warn
            : AmpereColors.volt;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SizedBox(
              width: 160,
              height: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 160,
                    height: 160,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: ratio),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, __) => CircularProgressIndicator(
                        value: v,
                        strokeWidth: 12,
                        strokeCap: StrokeCap.round,
                        backgroundColor: color.withOpacity(.12),
                        color: color,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.totalLoadAmps.toStringAsFixed(1),
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(
                                color: color, fontWeight: FontWeight.w800),
                      ),
                      Text('أمبير',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _cap(context, 'قاطع الوطني',
                    '${state.nationalAmps.toStringAsFixed(0)} أمبير'),
                _cap(context, 'اشتراك المولدة',
                    '${state.generatorAmps.toStringAsFixed(0)} أمبير'),
                _cap(context, 'كلفة الوطني',
                    iqd(state.nationalMonthlyCost)),
                _cap(context, 'كلفة المولدة',
                    iqd(state.generatorMonthlyCost)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _cap(BuildContext context, String label, String value) => Column(
        children: [
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AmpereColors.darkMuted)),
          const SizedBox(height: 2),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ],
      );
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({required this.device});
  final HomeDevice device;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    return Card(
      child: ListTile(
        title: Text(device.name),
        subtitle: Text(
            '${device.totalAmps.toStringAsFixed(1)} أمبير — ${device.monthlyKwh.toStringAsFixed(0)} كواط·س/شهر'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline, size: 20),
              onPressed: () =>
                  cubit.changeQuantity(device.deviceId, device.quantity - 1),
            ),
            Text('${device.quantity}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            IconButton(
              icon: const Icon(Icons.add_circle_outline,
                  size: 20, color: AmpereColors.volt),
              onPressed: () =>
                  cubit.changeQuantity(device.deviceId, device.quantity + 1),
            ),
          ],
        ),
      ),
    );
  }
}
