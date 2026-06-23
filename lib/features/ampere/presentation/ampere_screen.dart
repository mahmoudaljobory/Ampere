import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/domain/iraqi_electricity_tariff.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/bottom_sheet_scaffold.dart';
import '../../../core/widgets/device_picker_sheet.dart';
import '../../../core/widgets/info_row.dart';
import '../../../core/widgets/screen_description.dart';
import '../../../core/widgets/section_label.dart';
import '../../profile/domain/home_device.dart';
import '../../profile/presentation/cubit/profile_cubit.dart';
import '../../viral/presentation/viral_hub_screen.dart';
import '../../viral/truth_paper.dart';
import '../../report/presentation/report_card.dart';
import '../domain/cost_calculator.dart';
import '../domain/device.dart';
import 'cubit/ampere_cubit.dart';

class AmpereScreen extends StatelessWidget {
  const AmpereScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('حاسبة الأمبير والكلفة'),
        actions: [
          IconButton(
            tooltip: 'أدوات أمبير',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ViralHubScreen()),
            ),
            icon: const Icon(Icons.auto_awesome),
          ),
          IconButton(
            tooltip: 'إعدادات منطقتك',
            onPressed: () => _openSettings(context),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: BlocBuilder<AmpereCubit, AmpereState>(
        builder: (context, state) {
          final cubit = context.read<AmpereCubit>();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              const ScreenDescription(
                'اختر الجهاز واعرف كم يسحب وكم يكلفك شهرياً — حسب شرائح جباية وزارة الكهرباء العراقية.',
              ),
              const SizedBox(height: 16),
              _DevicePicker(
                selected: state.selected,
                onPick: cubit.selectDevice,
              ),
              const SizedBox(height: 16),
              SectionLabel(
                'ساعات التشغيل اليومية: ${state.hoursPerDay.toStringAsFixed(0)} ساعة',
              ),
              Slider(
                value: state.hoursPerDay,
                min: 1,
                max: 24,
                divisions: 23,
                label: '${state.hoursPerDay.toStringAsFixed(0)} ساعة',
                onChanged: cubit.setHours,
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: state.selected == null ? null : cubit.calculate,
                icon: const Icon(Icons.bolt),
                label: const Text('احسبها'),
              ),
              const SizedBox(height: 16),
              if (state.result != null)
                _CostResultCard(result: state.result!, settings: state.settings),
            ],
          );
        },
      ),
    );
  }

  void _openSettings(BuildContext context) {
    final cubit = context.read<AmpereCubit>();
    final s = cubit.state.settings;
    final baselineCtrl =
        TextEditingController(text: s.monthlyBaselineKwh.toStringAsFixed(0));
    final ampCtrl =
        TextEditingController(text: s.generatorPricePerAmp.toStringAsFixed(0));
    double hours = s.nationalHoursPerDay;
    var billingType = s.billingType;

    showAmpereBottomSheet(
      context,
      builder: (ctx, setSheet) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('إعدادات الطاقة في منطقتك',
                    style: Theme.of(ctx)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  'تعرفة الوطني حسب قرار وزارة الكهرباء — نظام الشرائح التصاعدي (2016، ثابت 2025–2026).',
                  style: Theme.of(ctx)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AmpereColors.darkMuted),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<IraqiBillingType>(
                  value: billingType,
                  decoration: const InputDecoration(labelText: 'فئة الاشتراك'),
                  items: IraqiBillingType.values
                      .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(t.label),
                          ))
                      .toList(),
                  onChanged: (v) =>
                      setSheet(() => billingType = v ?? billingType),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: baselineCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'استهلاكك الشهري الحالي على الوطني (كواط·س)',
                    helperText:
                        'لحساب كلفة الجهاز الجديد ضمن شريحتك الفعلية — اتركه 0 إن لم تعرف',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ampCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'سعر أمبير المولدة شهرياً (دينار)'),
                ),
                const SizedBox(height: 12),
                Text(
                    'ساعات تجهيز الوطني: ${hours.toStringAsFixed(0)} ساعة/يوم'),
                Slider(
                  value: hours,
                  min: 0,
                  max: 24,
                  divisions: 24,
                  onChanged: (v) => setSheet(() => hours = v),
                ),
                const SizedBox(height: 8),
                _TariffTable(type: billingType),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    cubit.setSettings(EnergySettings(
                      monthlyBaselineKwh:
                          double.tryParse(baselineCtrl.text) ??
                              s.monthlyBaselineKwh,
                      generatorPricePerAmp:
                          double.tryParse(ampCtrl.text) ??
                              s.generatorPricePerAmp,
                      nationalHoursPerDay: hours,
                      billingType: billingType,
                    ));
                    Navigator.pop(ctx);
                  },
                  child: const Text('حفظ'),
                ),
              ],
            ),
          ),
    );
  }
}

class _TariffTable extends StatelessWidget {
  const _TariffTable({required this.type});
  final IraqiBillingType type;

  @override
  Widget build(BuildContext context) {
    final tiers = IraqiElectricityTariff.tiersFor(type);
    return Card(
      color: AmpereColors.volt.withOpacity(.06),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('جدول الشرائح الرسمي',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final tier in tiers)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  '${tier.label}: ${tier.pricePerKwh.round()} د.ع/كواط·س',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DevicePicker extends StatelessWidget {
  const _DevicePicker({required this.selected, required this.onPick});
  final Device? selected;
  final void Function(Device) onPick;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _open(context),
      child: Card(
        child: ListTile(
          leading: const Icon(Icons.devices_other, color: AmpereColors.volt),
          title: Text(selected?.name ?? 'اختر الجهاز'),
          subtitle: selected == null
              ? const Text('من مكتبة الأجهزة العراقية')
              : Text('${selected!.watts.round()} واط — ${selected!.category}'),
          trailing: const Icon(Icons.expand_more),
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    showDevicePickerSheet(
      context,
      onPick: (d) => onPick(d),
    );
  }
}

class _CostResultCard extends StatelessWidget {
  const _CostResultCard({required this.result, required this.settings});
  final DeviceCostResult result;
  final EnergySettings settings;

  @override
  Widget build(BuildContext context) {
    final total = result.totalMonthlyCost;
    final effectiveRate = result.nationalMonthlyKwh > 0
        ? result.nationalMonthlyCost / result.nationalMonthlyKwh
        : 0.0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(result.device.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              iqd(total),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: AmpereColors.volt, fontWeight: FontWeight.w800),
            ),
            Text('الكلفة الشهرية التقريبية (شرائح وطني + مولدة)',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AmpereColors.darkMuted)),
            const Divider(height: 28),
            InfoRow('السحب أثناء التشغيل', amps(result.runningAmps)),
            if (result.startupAmps > result.runningAmps * 1.2)
              InfoRow('سحب لحظة الإقلاع', amps(result.startupAmps),
                  color: AmpereColors.warn),
            InfoRow('أمبيرات المولدة اللازمة',
                '${result.generatorAmpsNeeded} أمبير'),
            InfoRow('الاستهلاك الشهري', fmtKwh(result.monthlyKwh)),
            InfoRow('حصة الوطني', fmtKwh(result.nationalMonthlyKwh)),
            InfoRow('كلفة الوطني (شرائح)', iqd(result.nationalMonthlyCost)),
            if (effectiveRate > 0)
              InfoRow(
                'سعر فعلي للوطني',
                '${effectiveRate.round()} د.ع/كواط·س',
                color: AmpereColors.darkMuted,
              ),
            InfoRow('حصة المولدة', iqd(result.generatorMonthlyCost)),
            if (result.nationalTierLines.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('موقعك في الشرائح بعد إضافة الجهاز',
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
              for (final line in result.nationalTierLines)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${line.label}: ${line.kwh.round()} كواط·س × ${line.pricePerKwh.round()} = ${iqd(line.subtotal)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AmpereColors.darkMuted,
                        ),
                  ),
                ),
            ],
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => shareReportCard(
                    context,
                    ReportCardData(
                      title: 'حسبة الأمبير',
                      headline: iqd(total),
                      subtitle:
                          '${result.device.name} — ${result.hoursPerDay.toStringAsFixed(0)} ساعة/يوم',
                      rows: [
                        ('السحب', amps(result.runningAmps)),
                        ('أمبيرات المولدة',
                            '${result.generatorAmpsNeeded} أمبير'),
                        ('الاستهلاك', fmtKwh(result.monthlyKwh)),
                        ('كلفة الوطني', iqd(result.nationalMonthlyCost)),
                      ],
                    ),
                  ),
                  icon: const Icon(Icons.share),
                  label: const Text('شارك'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.read<ProfileCubit>().addDevice(HomeDevice(
                          deviceId: result.device.id,
                          name: result.device.name,
                          watts: result.device.watts,
                          hoursPerDay: result.hoursPerDay,
                        ));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('أُضيف إلى ملف بيتك')),
                    );
                  },
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('أضف لبيتي'),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

}
