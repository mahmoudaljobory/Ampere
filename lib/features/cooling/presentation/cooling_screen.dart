import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../admin/presentation/widgets/promo_banner_strip.dart';
import '../../report/presentation/report_card.dart';
import '../domain/cooling_calculator.dart';
import 'cubit/cooling_cubit.dart';

class CoolingScreen extends StatefulWidget {
  const CoolingScreen({super.key});

  @override
  State<CoolingScreen> createState() => _CoolingScreenState();
}

class _CoolingScreenState extends State<CoolingScreen> {
  final _length = TextEditingController(text: '4');
  final _width = TextEditingController(text: '4');
  double _height = 3.0;
  bool _topFloor = false;
  bool _insulated = false;
  bool _kitchenOrShop = false;
  int _occupants = 2;
  SunExposure _sun = SunExposure.east;

  @override
  void dispose() {
    _length.dispose();
    _width.dispose();
    super.dispose();
  }

  void _calculate() {
    final l = double.tryParse(_length.text);
    final w = double.tryParse(_width.text);
    if (l == null || w == null || l <= 0 || w <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل طول وعرض الغرفة بالمتر')),
      );
      return;
    }
    final cubit = context.read<CoolingCubit>();
    cubit.update(RoomSpecs(
      lengthM: l,
      widthM: w,
      heightM: _height,
      topFloor: _topFloor,
      sun: _sun,
      goodInsulation: _insulated,
      occupants: _occupants,
      kitchenOrShop: _kitchenOrShop,
    ));
    cubit.calculate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حاسبة التبريد')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const PromoBannerStrip(placement: 'cooling'),
          const PromoAnnouncementStrip(),
          Text(
            'لا تخمّن سعة المكيف — احسبها على ظروف غرفتك وصيف العراق.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AmpereColors.darkMuted),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _length,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'الطول (متر)'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _width,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'العرض (متر)'),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          _label(context, 'ارتفاع السقف: ${_height.toStringAsFixed(1)} م'),
          Slider(
            value: _height,
            min: 2.5,
            max: 4.5,
            divisions: 8,
            label: '${_height.toStringAsFixed(1)} م',
            onChanged: (v) => setState(() => _height = v),
          ),
          _label(context, 'اتجاه أكبر واجهة للشمس'),
          const SizedBox(height: 8),
          SegmentedButton<SunExposure>(
            segments: const [
              ButtonSegment(value: SunExposure.north, label: Text('شمال')),
              ButtonSegment(value: SunExposure.east, label: Text('شرق')),
              ButtonSegment(value: SunExposure.south, label: Text('جنوب')),
              ButtonSegment(value: SunExposure.west, label: Text('غرب')),
            ],
            selected: {_sun},
            onSelectionChanged: (s) => setState(() => _sun = s.first),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('طابق أخير (سقف مكشوف للشمس)'),
            value: _topFloor,
            onChanged: (v) => setState(() => _topFloor = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('السقف معزول (عزل ثانوي)'),
            value: _insulated,
            onChanged: (v) => setState(() => _insulated = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('مطبخ أو محل تجاري'),
            value: _kitchenOrShop,
            onChanged: (v) => setState(() => _kitchenOrShop = v),
          ),
          Row(
            children: [
              _label(context, 'عدد الأشخاص المعتاد: $_occupants'),
              const Spacer(),
              IconButton(
                onPressed: () =>
                    setState(() => _occupants = (_occupants - 1).clamp(1, 12)),
                icon: const Icon(Icons.remove_circle_outline),
              ),
              IconButton(
                onPressed: () =>
                    setState(() => _occupants = (_occupants + 1).clamp(1, 12)),
                icon: const Icon(Icons.add_circle_outline,
                    color: AmpereColors.volt),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.bolt),
            label: const Text('احسبها'),
          ),
          const SizedBox(height: 16),
          BlocBuilder<CoolingCubit, CoolingState>(
            builder: (context, state) {
              final r = state.result;
              if (r == null) return const SizedBox.shrink();
              return _CoolingResultCard(result: r, specs: state.specs);
            },
          ),
        ],
      ),
    );
  }

  Widget _label(BuildContext context, String text) => Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(fontWeight: FontWeight.w600),
      );
}

class _CoolingResultCard extends StatelessWidget {
  const _CoolingResultCard({required this.result, required this.specs});
  final CoolingResult result;
  final RoomSpecs specs;

  @override
  Widget build(BuildContext context) {
    final tons = result.recommendedTons;
    final tonsLabel = tons == tons.roundToDouble()
        ? tons.toStringAsFixed(0)
        : tons.toStringAsFixed(1);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('غرفتك تحتاج',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'سبلت $tonsLabel طن',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: AmpereColors.volt,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(
              '${result.btu.round()} BTU (الحاجة الدقيقة: ${result.exactTons.toStringAsFixed(2)} طن)',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AmpereColors.darkMuted),
            ),
            const Divider(height: 28),
            Row(
              children: [
                Expanded(
                  child: _miniStat(context, 'سحب عادي',
                      '${result.estimatedAmps.toStringAsFixed(1)} أمبير'),
                ),
                Expanded(
                  child: _miniStat(context, 'سحب انفرتر',
                      '${result.estimatedAmpsInverter.toStringAsFixed(1)} أمبير',
                      color: AmpereColors.charge),
                ),
              ],
            ),
            const Divider(height: 28),
            Text('كيف حسبناها؟',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...result.breakdown.map((b) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check,
                          size: 16, color: AmpereColors.charge),
                      const SizedBox(width: 6),
                      Expanded(
                          child: Text(b,
                              style: Theme.of(context).textTheme.bodySmall)),
                    ],
                  ),
                )),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => shareReportCard(
                context,
                ReportCardData(
                  title: 'حسبة التبريد',
                  headline: 'سبلت $tonsLabel طن',
                  subtitle:
                      'غرفة ${specs.areaM2.toStringAsFixed(0)} م² — ${result.btu.round()} BTU',
                  rows: [
                    ('سحب سبلت عادي',
                        '${result.estimatedAmps.toStringAsFixed(1)} أمبير'),
                    ('سحب سبلت انفرتر',
                        '${result.estimatedAmpsInverter.toStringAsFixed(1)} أمبير'),
                  ],
                ),
              ),
              icon: const Icon(Icons.share),
              label: const Text('شارك بطاقة التقرير'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniStat(BuildContext context, String label, String value,
          {Color color = AmpereColors.volt}) =>
      Column(
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.w700)),
        ],
      );
}
