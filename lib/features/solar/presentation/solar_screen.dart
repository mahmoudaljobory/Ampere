import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/breakdown_list.dart';
import '../../../core/widgets/info_row.dart';
import '../../../core/widgets/screen_description.dart';
import '../../../core/widgets/section_label.dart';
import '../../../core/widgets/stat_column.dart';
import '../../profile/presentation/cubit/profile_cubit.dart';
import '../../monitor/presentation/monitor_view.dart';
import '../../report/presentation/report_card.dart';
import '../domain/solar_calculator.dart';
import 'cubit/solar_cubit.dart';

class SolarScreen extends StatelessWidget {
  const SolarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الطاقة الشمسية'),
          bottom: const TabBar(
            indicatorColor: AmpereColors.charge,
            labelColor: AmpereColors.charge,
            tabs: [
              Tab(text: 'حاسبة المنظومة'),
              Tab(text: 'الدليل'),
              Tab(text: 'مراقبة مباشرة'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_CalculatorTab(), _GuideTab(), MonitorView()],
        ),
      ),
    );
  }
}

/// ---------------- تبويب 1: حاسبة تحجيم المنظومة ----------------

class _CalculatorTab extends StatefulWidget {
  const _CalculatorTab();

  @override
  State<_CalculatorTab> createState() => _CalculatorTabState();
}

class _CalculatorTabState extends State<_CalculatorTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _dailyKwh = TextEditingController(text: '15');
  final _peakLoad = TextEditingController(text: '3500');
  double _backupHours = 8;
  double _panelWatts = 585;
  BatteryChemistry _battery = BatteryChemistry.lifepo4;
  SystemType _type = SystemType.hybrid;

  @override
  void dispose() {
    _dailyKwh.dispose();
    _peakLoad.dispose();
    super.dispose();
  }

  void _importFromProfile() {
    final p = context.read<ProfileCubit>().state;
    if (p.devices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('ملف بيتك فارغ — أضف أجهزتك أولاً من تبويب «بيتي»')));
      return;
    }
    final daily = p.devices.fold(0.0, (s, d) => s + d.monthlyKwh) / 30;
    final peak = p.totalLoadAmps * 220;
    setState(() {
      _dailyKwh.text = daily.toStringAsFixed(1);
      _peakLoad.text = peak.round().toString();
    });
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('استوردنا استهلاك بيتك من ملفك')));
  }

  void _calculate() {
    final daily = double.tryParse(_dailyKwh.text);
    final peak = double.tryParse(_peakLoad.text);
    if (daily == null || peak == null || daily <= 0 || peak <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('أدخل الاستهلاك اليومي وأعلى حمل')));
      return;
    }
    final profile = context.read<ProfileCubit>().state;
    final cubit = context.read<SolarCubit>();
    cubit.update(SolarInputs(
      dailyKwh: daily,
      peakLoadW: peak,
      backupHours: _backupHours,
      panelWatts: _panelWatts,
      battery: _battery,
      type: _type,
    ));
    final nationalKwh = profile.devices.fold(0.0, (s, d) => s + d.monthlyKwh) *
        (profile.nationalHoursPerDay / 24);
    cubit.calculate(
      ampPrice: profile.ampPrice,
      monthlyNationalKwh: nationalKwh > 0 ? nationalKwh : 750,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        const ScreenDescription(
          'صمّم منظومتك بنفسك قبل ما تسمع عروض المكاتب — واعرف السعر العادل.',
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: TextField(
              controller: _dailyKwh,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration:
                  const InputDecoration(labelText: 'استهلاكك اليومي (كواط·س)'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _peakLoad,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'أعلى حمل (واط)'),
            ),
          ),
        ]),
        TextButton.icon(
          onPressed: _importFromProfile,
          icon: const Icon(Icons.home_outlined, size: 18),
          label: const Text('استورد من ملف بيتي'),
        ),
        const SizedBox(height: 4),
        const SectionLabel('نوع المنظومة'),
        const SizedBox(height: 8),
        ...SystemType.values.map((t) => RadioListTile<SystemType>(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(t.label),
              value: t,
              groupValue: _type,
              onChanged: (v) => setState(() => _type = v!),
            )),
        const SizedBox(height: 8),
        const SectionLabel('نوع البطاريات'),
        const SizedBox(height: 8),
        SegmentedButton<BatteryChemistry>(
          segments: BatteryChemistry.values
              .map((b) => ButtonSegment(value: b, label: Text(b.label)))
              .toList(),
          selected: {_battery},
          onSelectionChanged: (s) => setState(() => _battery = s.first),
        ),
        const SizedBox(height: 16),
        SectionLabel(
            'ساعات الاحتياط على البطارية: ${_backupHours.toStringAsFixed(0)} ساعة'),
        Slider(
          value: _backupHours,
          min: 2,
          max: 24,
          divisions: 22,
          label: '${_backupHours.toStringAsFixed(0)} ساعة',
          onChanged: (v) => setState(() => _backupHours = v),
        ),
        SectionLabel('قدرة اللوح الواحد: ${_panelWatts.round()} واط'),
        Slider(
          value: _panelWatts,
          min: 450,
          max: 720,
          divisions: 9,
          label: '${_panelWatts.round()} واط',
          onChanged: (v) => setState(() => _panelWatts = v),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: _calculate,
          icon: const Icon(Icons.solar_power),
          label: const Text('صمّم منظومتي'),
        ),
        const SizedBox(height: 16),
        BlocBuilder<SolarCubit, SolarState>(
          builder: (context, state) {
            final r = state.result;
            if (r == null) return const SizedBox.shrink();
            return _SolarResultCard(result: r, inputs: state.inputs);
          },
        ),
      ],
    );
  }
}

class _SolarResultCard extends StatelessWidget {
  const _SolarResultCard({required this.result, required this.inputs});
  final SolarResult result;
  final SolarInputs inputs;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('منظومتك المقترحة',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: StatColumn(
                  label: 'لوح ${inputs.panelWatts.round()} واط',
                  value: '${result.panelCount}',
                  color: AmpereColors.charge,
                  valueStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AmpereColors.charge, fontWeight: FontWeight.w800),
                ),
              ),
              Expanded(
                child: StatColumn(
                  label: 'كيلوواط انفرتر',
                  value: '${result.inverterKw}',
                  color: AmpereColors.charge,
                  valueStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AmpereColors.charge, fontWeight: FontWeight.w800),
                ),
              ),
              if (result.batteryUnits48v100ah > 0)
                Expanded(
                  child: StatColumn(
                    label: 'بطارية 48V/100Ah',
                    value: '${result.batteryUnits48v100ah}',
                    color: AmpereColors.charge,
                    valueStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AmpereColors.charge, fontWeight: FontWeight.w800),
                  ),
                ),
            ]),
            const Divider(height: 28),
            InfoRow('قدرة الألواح الكلية',
                '${result.pvKw.toStringAsFixed(1)} كيلوواط'),
            if (result.batteryKwh > 0)
              InfoRow('سعة البطاريات',
                  '${result.batteryKwh.toStringAsFixed(1)} كواط·س'),
            InfoRow('الكلفة التقديرية', iqd(result.estimatedCostIqd),
                color: AmpereColors.warn),
            InfoRow('التوفير الشهري',
                iqd(result.estimatedMonthlySavingIqd),
                color: AmpereColors.charge),
            InfoRow('استرداد رأس المال',
                '${(result.paybackMonths / 12).toStringAsFixed(1)} سنة'),
            const Divider(height: 28),
            Text('كيف حسبناها؟',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...buildBreakdownList(result.breakdown),
            ...buildWarningList(result.warnings),
            const SizedBox(height: 8),
            const ScreenDescription(
              'الأسعار تقديرية للاسترشاد وتتغير بالسوق — اعتمد عروضاً من مكاتب موثقة.',
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => shareReportCard(
                context,
                ReportCardData(
                  title: 'منظومتي الشمسية',
                  headline:
                      '${result.pvKw.toStringAsFixed(1)} كيلوواط شمسي',
                  subtitle:
                      '${result.panelCount} لوح + انفرتر ${result.inverterKw} كيلوواط + ${result.batteryUnits48v100ah} بطارية',
                  rows: [
                    ('الكلفة التقديرية', iqd(result.estimatedCostIqd)),
                    ('التوفير الشهري',
                        iqd(result.estimatedMonthlySavingIqd)),
                    ('الاسترداد',
                        '${(result.paybackMonths / 12).toStringAsFixed(1)} سنة'),
                  ],
                ),
              ),
              icon: const Icon(Icons.share),
              label: const Text('شارك بطاقة المنظومة'),
            ),
          ],
        ),
      ),
    );
  }

}

/// ---------------- تبويب 2: الدليل التعليمي ----------------

class _GuideTab extends StatelessWidget {
  const _GuideTab();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: solarGuide.length,
      itemBuilder: (context, i) {
        final item = solarGuide[i];
        return Card(
          child: ExpansionTile(
            shape: const Border(),
            leading:
                const Icon(Icons.solar_power_outlined, color: AmpereColors.charge),
            title: Text(item.title,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Text(item.body, style: Theme.of(context).textTheme.bodyMedium),
              if (item.tip != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AmpereColors.charge.withOpacity(.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lightbulb_outline,
                          size: 18, color: AmpereColors.charge),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(item.tip!,
                              style: Theme.of(context).textTheme.bodySmall)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
