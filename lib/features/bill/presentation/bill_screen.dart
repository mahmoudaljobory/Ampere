import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../report/presentation/report_card.dart';
import '../../viral/truth_paper.dart';
import '../domain/bill_calculator.dart';

class BillScreen extends StatefulWidget {
  const BillScreen({super.key});

  @override
  State<BillScreen> createState() => _BillScreenState();
}

class _BillScreenState extends State<BillScreen> {
  final _prev = TextEditingController();
  final _curr = TextEditingController();
  final _paid = TextEditingController();
  final _area = TextEditingController(text: 'بغداد');
  final _calc = BillCalculator();
  BillAnalysis? _result;

  @override
  void dispose() {
    _prev.dispose();
    _curr.dispose();
    _paid.dispose();
    _area.dispose();
    super.dispose();
  }

  void _run() {
    final p = double.tryParse(_prev.text);
    final c = double.tryParse(_curr.text);
    if (p == null || c == null || c < p) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل قراءة سابقة وحالية صحيحة')),
      );
      return;
    }
    setState(() {
      _result = _calc.analyze(
        previousReading: p,
        currentReading: c,
        actualBillPaid: double.tryParse(_paid.text),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حاسبة فاتورة الكهرباء')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'قارن فاتورتك بشرائح وزارة الكهرباء — واكتشف إن كنت تدفع زيادة.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AmpereColors.darkMuted),
          ),
          const SizedBox(height: 16),
          TextField(
              controller: _area,
              decoration: const InputDecoration(labelText: 'منطقتك')),
          const SizedBox(height: 12),
          TextField(
            controller: _prev,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'قراءة العداد السابقة (كواط·س)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _curr,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'قراءة العداد الحالية (كواط·س)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _paid,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'مبلغ الفاتورة المكتوب (اختياري)',
              helperText: 'للمقارنة — هل أنت تدفع زيادة؟',
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _run,
            icon: const Icon(Icons.calculate),
            label: const Text('احسب فاتورتك'),
          ),
          if (_result != null) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(iqd(_result!.expectedBill),
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(
                                color: AmpereColors.volt,
                                fontWeight: FontWeight.w800)),
                    Text('الفاتورة المتوقعة',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall),
                    const Divider(height: 24),
                    _row('الاستهلاك', fmtKwh(_result!.consumptionKwh)),
                    _row('شريحتك', _result!.tierLabel),
                    _row('سعر فعلي', '${_result!.effectiveRate.round()} د.ع/كواط·س'),
                    if (_result!.actualBill != null) ...[
                      _row('المكتوب بالفاتورة', iqd(_result!.actualBill!)),
                      if (_result!.difference != null)
                        _row('الفرق', iqd(_result!.difference!.abs()),
                            color: _result!.isOvercharged == true
                                ? AmpereColors.overload
                                : AmpereColors.charge),
                    ],
                    const SizedBox(height: 8),
                    Text(_result!.verdict,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: _result!.isOvercharged == true
                                ? AmpereColors.overload
                                : AmpereColors.charge,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => shareReportCard(
                        context,
                        TruthPaper.billTruth(
                          area: _area.text.trim().isEmpty
                              ? 'بغداد'
                              : _area.text.trim(),
                          consumptionKwh: _result!.consumptionKwh,
                          expectedBill: _result!.expectedBill,
                          verdict: _result!.verdict,
                          actualBill: _result!.actualBill,
                        ),
                      ),
                      icon: const Icon(Icons.share),
                      label: const Text('شارك ورقة الحقيقة'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String l, String v, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(l)),
          Text(v,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: color ?? AmpereColors.charge)),
        ]),
      );
}
