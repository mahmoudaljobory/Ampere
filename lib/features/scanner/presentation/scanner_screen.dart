import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../ampere/presentation/cubit/ampere_cubit.dart';
import '../../profile/domain/home_device.dart';
import '../../profile/presentation/cubit/profile_cubit.dart';
import '../../report/presentation/report_card.dart';
import '../../viral/truth_paper.dart';
import '../domain/scam_detector.dart';
import 'cubit/scanner_cubit.dart';

/// «عين أمبير» — صوّر لوحة المواصفات داخل المعرض واعرف الحقيقة.
class ScannerScreen extends StatelessWidget {
  const ScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ScannerCubit(),
      child: Scaffold(
        appBar: AppBar(title: const Text('عين أمبير')),
        body: BlocBuilder<ScannerCubit, ScannerState>(
          builder: (context, state) {
            final cubit = context.read<ScannerCubit>();
            return switch (state) {
              ScannerIdle() => _Idle(onScan: cubit.scan),
              ScannerLoading(:final imagePath) => _Loading(imagePath),
              ScannerFailure(:final message) =>
                _Failure(message: message, onRetry: cubit.reset),
              ScannerSuccess(:final result, :final imagePath) =>
                _Success(result: result, imagePath: imagePath, onAgain: cubit.reset),
            };
          },
        ),
      ),
    );
  }
}

class _Idle extends StatelessWidget {
  const _Idle({required this.onScan});
  final Future<void> Function({bool fromGallery}) onScan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.center_focus_strong,
              size: 84, color: AmpereColors.volt),
          const SizedBox(height: 16),
          Text(
            'صوّر لوحة مواصفات أي جهاز\nواعرف حقيقته بثوانٍ',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'اللوحة المعدنية الصغيرة على جانب الجهاز أو خلفه — قرّب الكاميرا حتى تكون الأرقام واضحة.',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AmpereColors.darkMuted),
          ),
          const SizedBox(height: 32),
          if (defaultTargetPlatform != TargetPlatform.android &&
              defaultTargetPlatform != TargetPlatform.iOS) ...[
            OutlinedButton.icon(
              onPressed: () => onScan(fromGallery: true),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('اختر صورة اللوحة'),
            ),
            const SizedBox(height: 12),
            Text(
              'الكاميرا المباشرة غير مدعومة على سطح المكتب — اختر صورة محفوظة.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AmpereColors.darkMuted),
            ),
          ] else ...[
            ElevatedButton.icon(
              onPressed: () => onScan(),
              icon: const Icon(Icons.photo_camera),
              label: const Text('صوّر اللوحة'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => onScan(fromGallery: true),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('اختر من المعرض'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading(this.imagePath);
  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(File(imagePath),
                width: 220, height: 220, fit: BoxFit.cover),
          ),
          const SizedBox(height: 24),
          const CircularProgressIndicator(color: AmpereColors.volt),
          const SizedBox(height: 16),
          const Text('عين أمبير تقرأ اللوحة...'),
        ],
      ),
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline,
                size: 64, color: AmpereColors.overload),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: onRetry, child: const Text('حاول مجدداً')),
          ],
        ),
      ),
    );
  }
}

class _Success extends StatefulWidget {
  const _Success(
      {required this.result, required this.imagePath, required this.onAgain});
  final dynamic result;
  final String imagePath;
  final VoidCallback onAgain;

  @override
  State<_Success> createState() => _SuccessState();
}

class _SuccessState extends State<_Success> {
  final _claimed = TextEditingController();
  bool _useTons = false;

  @override
  void dispose() {
    _claimed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final amps = result.amps ?? (result.watts / 220);
    final claimedW = double.tryParse(_claimed.text);
    final actualW = result.watts.toDouble();
    final scam = claimedW != null && claimedW > 0
        ? ScamDetector().analyze(
            actualWatts: actualW,
            claimedWatts:
                _useTons ? ScamDetector.tonsToWatts(claimedW) : claimedW,
          )
        : null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(File(widget.imagePath),
                          width: 72, height: 72, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(result.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          if (result.model != null)
                            Text('موديل: ${result.model}',
                                style: Theme.of(context).textTheme.bodySmall),
                          Text('دقة القراءة ${(result.confidence * 100).round()}%',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AmpereColors.charge)),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 28),
                _row(context, 'القدرة الحقيقية', '${result.watts.round()} واط'),
                _row(context, 'السحب التقريبي',
                    '${amps.toStringAsFixed(1)} أمبير'),
                _row(context, 'الفولتية', '${result.volts.round()} فولت'),
                if (result.notes != null)
                  _row(context, 'ملاحظة', result.notes!,
                      color: AmpereColors.warn),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: AmpereColors.overload.withOpacity(.08),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('كاشف الغش — ماذا قال البائع؟',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('واط')),
                    ButtonSegment(value: true, label: Text('طن تبريد')),
                  ],
                  selected: {_useTons},
                  onSelectionChanged: (s) =>
                      setState(() => _useTons = s.first),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _claimed,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: _useTons
                        ? 'ادّعى البائع (طن)'
                        : 'ادّعى البائع (واط)',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                if (scam != null) ...[
                  const SizedBox(height: 12),
                  Text(scam.verdict,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: scam.isScam
                              ? AmpereColors.overload
                              : AmpereColors.charge)),
                  if (scam.isScam)
                    OutlinedButton.icon(
                      onPressed: () => shareReportCard(
                        context,
                        TruthPaper.scamTruth(
                          claimedWatts: scam.claimedWatts,
                          actualWatts: scam.actualWatts,
                          verdict: scam.verdict,
                          overpay: scam.estimatedOverpayIqd,
                        ),
                      ),
                      icon: const Icon(Icons.share),
                      label: const Text('شارع كشف الغش'),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () {
            context.read<AmpereCubit>()
              ..selectDevice(result.toDevice())
              ..calculate();
            Navigator.pop(context);
          },
          icon: const Icon(Icons.bolt),
          label: const Text('احسب كلفته الشهرية'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () {
            final d = result.toDevice();
            context.read<ProfileCubit>().addDevice(HomeDevice(
                deviceId: d.id, name: d.name, watts: d.watts));
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('أُضيف إلى ملف بيتك')));
          },
          icon: const Icon(Icons.home_outlined),
          label: const Text('أضف لملف بيتي'),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: widget.onAgain,
          icon: const Icon(Icons.refresh),
          label: const Text('مسح جهاز آخر'),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, String label, String value,
          {Color color = AmpereColors.volt}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(label)),
          Flexible(
              child: Text(value,
                  style: TextStyle(fontWeight: FontWeight.w700, color: color))),
        ]),
      );
}
