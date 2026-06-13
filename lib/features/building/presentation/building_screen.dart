import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../report/presentation/report_card.dart';
import '../../viral/truth_paper.dart';
import '../domain/building_calculator.dart';

class BuildingScreen extends StatefulWidget {
  const BuildingScreen({super.key});

  @override
  State<BuildingScreen> createState() => _BuildingScreenState();
}

class _BuildingScreenState extends State<BuildingScreen> {
  final _name = TextEditingController(text: 'بناية السلام');
  final _genAmps = TextEditingController(text: '50');
  final _ampPrice = TextEditingController(text: '12000');
  final _calc = BuildingCalculator();
  final _units = <_Unit>[
    _Unit('الطابق 1', '12'),
    _Unit('الطابق 2', '10'),
    _Unit('الطابق 3', '8'),
  ];
  BuildingSplitResult? _result;

  @override
  void dispose() {
    _name.dispose();
    _genAmps.dispose();
    _ampPrice.dispose();
    super.dispose();
  }

  void _run() {
    final apartments = _units
        .map((u) => (
              u.nameCtrl.text.trim().isEmpty ? 'شقة' : u.nameCtrl.text.trim(),
              double.tryParse(u.ampsCtrl.text) ?? 0,
            ))
        .where((a) => a.$2 > 0)
        .toList();
    if (apartments.isEmpty) return;
    setState(() {
      _result = _calc.calculate(
        apartments: apartments,
        generatorAmps: double.tryParse(_genAmps.text) ?? 50,
        ampPriceMonthly: double.tryParse(_ampPrice.text) ?? 12000,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مولدة البناية')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'وزّع كلفة المولدة بعدالة — كل شقة تدفع حسب سحبها، مو بالتساوي.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AmpereColors.darkMuted),
          ),
          const SizedBox(height: 16),
          TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'اسم البناية')),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _genAmps,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'أمبيرات المولدة'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _ampPrice,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'سعر الأمبير/شهر'),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          Text('شقق البناية وحمل كل واحدة (أمبير)',
              style: Theme.of(context).textTheme.titleSmall),
          ..._units.map((u) => Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(children: [
                  Expanded(
                      flex: 2,
                      child: TextField(
                        controller: u.nameCtrl,
                        decoration:
                            const InputDecoration(labelText: 'الشقة'),
                      )),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: u.ampsCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'أمبير'),
                    ),
                  ),
                ]),
              )),
          TextButton.icon(
            onPressed: () =>
                setState(() => _units.add(_Unit('شقة جديدة', ''))),
            icon: const Icon(Icons.add),
            label: const Text('أضف شقة'),
          ),
          ElevatedButton(onPressed: _run, child: const Text('وزّع بالعدالة')),
          if (_result != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(iqd(_result!.monthlyGeneratorCost),
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                                color: AmpereColors.volt,
                                fontWeight: FontWeight.w800)),
                    Text(_result!.verdict,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: _result!.overload
                                ? AmpereColors.overload
                                : AmpereColors.charge)),
                    const Divider(height: 24),
                    ..._result!.apartments.map((a) => ListTile(
                          title: Text(a.name),
                          subtitle: Text(
                              '${a.loadAmps.toStringAsFixed(1)} أمبير — ${a.sharePercent.toStringAsFixed(0)}%'),
                          trailing: Text(iqd(a.fairShareIqd),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AmpereColors.charge)),
                        )),
                    Row(children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Share.share(
                              BuildingCalculator.shareText(_result!)),
                          icon: const Icon(Icons.chat),
                          label: const Text('واتساب البناية'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => shareReportCard(
                            context,
                            TruthPaper.buildingTruth(
                              buildingName: _name.text,
                              totalAmps: _result!.totalLoadAmps,
                              generatorAmps: _result!.generatorAmps,
                              monthlyCost: _result!.monthlyGeneratorCost,
                              verdict: _result!.verdict,
                            ),
                          ),
                          icon: const Icon(Icons.share),
                          label: const Text('ورقة الحقيقة'),
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Unit {
  _Unit(String name, String amps)
      : nameCtrl = TextEditingController(text: name),
        ampsCtrl = TextEditingController(text: amps);
  final TextEditingController nameCtrl;
  final TextEditingController ampsCtrl;
}
