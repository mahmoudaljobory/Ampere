import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../data/outage_repository.dart';

class OutageMapScreen extends StatefulWidget {
  const OutageMapScreen({super.key});

  @override
  State<OutageMapScreen> createState() => _OutageMapScreenState();
}

class _OutageMapScreenState extends State<OutageMapScreen> {
  OutageRepository? _repo;
  List<AreaOutageSummary> _summaries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _repo ??= await OutageRepository.create();
      if (!mounted) return;
      setState(() {
        _summaries = _repo!.summaries();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('تعذر تحميل التقارير — حاول مجدداً')),
      );
    }
  }

  Future<void> _report() async {
    _repo ??= await OutageRepository.create();
    var area = OutageRepository.baghdadAreas.first;
    var hours = 8.0;
    var genOk = true;
    final note = TextEditingController();

    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('سجّل تجهيز منطقتك اليوم',
                  style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: area,
                decoration: const InputDecoration(labelText: 'المنطقة'),
                items: OutageRepository.baghdadAreas
                    .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                    .toList(),
                onChanged: (v) => setS(() => area = v ?? area),
              ),
              Text('ساعات الوطني اليوم: ${hours.round()}'),
              Slider(
                value: hours,
                min: 0,
                max: 24,
                divisions: 24,
                onChanged: (v) => setS(() => hours = v),
              ),
              SwitchListTile(
                title: const Text('المولدة شغّالة؟'),
                value: genOk,
                onChanged: (v) => setS(() => genOk = v),
              ),
              TextField(
                controller: note,
                decoration: const InputDecoration(
                    labelText: 'ملاحظة (اختياري)'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () async {
                  await _repo!.addReport(OutageReport(
                    id: 'r_${DateTime.now().millisecondsSinceEpoch}',
                    area: area,
                    nationalHours: hours,
                    reportedAt: DateTime.now(),
                    note: note.text.trim(),
                    generatorOk: genOk,
                  ));
                  if (ctx.mounted) Navigator.pop(ctx);
                  await _load();
                },
                child: const Text('نشر للجيران'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('خريطة القطع التعاونية')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'outage-report-fab',
        onPressed: _report,
        icon: const Icon(Icons.add_location_alt),
        label: const Text('سجّل منطقتك'),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AmpereColors.volt))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              children: [
                Text(
                  'تقارير الجيران خلال 24 ساعة — ساعات تجهيز الوطني حسب المنطقة.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AmpereColors.darkMuted),
                ),
                const SizedBox(height: 12),
                if (_summaries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 48),
                    child: Center(
                        child: Text('لا تقارير بعد — كن أول من يسجّل منطقته')),
                  )
                else
                  ..._summaries.map((s) {
                    final color = s.avgNationalHours >= 12
                        ? AmpereColors.charge
                        : s.avgNationalHours >= 6
                            ? AmpereColors.warn
                            : AmpereColors.overload;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: color.withOpacity(.15),
                          child: Text('${s.avgNationalHours.round()}',
                              style: TextStyle(
                                  color: color, fontWeight: FontWeight.w800)),
                        ),
                        title: Text(s.area,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          '${s.reportCount} تقرير — مولدة ${(s.generatorOkRatio * 100).round()}% شغّالة',
                        ),
                        trailing: Text('ساعة وطني',
                            style: TextStyle(
                                color: color, fontWeight: FontWeight.w700)),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}
