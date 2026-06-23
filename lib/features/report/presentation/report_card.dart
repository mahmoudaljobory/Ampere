import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';

enum TruthAlertLevel { ok, warn, danger }

/// «بطاقة تقرير أمبير / ورقة الحقيقة» — محرك النمو الفايروسي.
class ReportCardData {
  const ReportCardData({
    required this.title,
    required this.headline,
    required this.subtitle,
    this.rows = const [],
    this.areaName,
    this.verdict,
    this.alertLevel = TruthAlertLevel.ok,
  });

  final String title;
  final String headline;
  final String subtitle;
  final List<(String, String)> rows;
  final String? areaName;
  final String? verdict;
  final TruthAlertLevel alertLevel;
}

Future<void> shareReportCard(BuildContext context, ReportCardData data) async {
  final key = GlobalKey();
  final overlay = OverlayEntry(
    builder: (_) => Positioned(
      left: -2000,
      child: Material(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: RepaintBoundary(
            key: key,
            child: AmpereReportCard(data: data),
          ),
        ),
      ),
    ),
  );
  Overlay.of(context).insert(overlay);
  await WidgetsBinding.instance.endOfFrame;

  try {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) throw StateError('فشل تحويل الصورة');
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/ampere_truth.png');
    await file.writeAsBytes(bytes.buffer.asUint8List());

    final shareText = StringBuffer('⚡ ورقة الحقيقة — أمبير\n');
    if (data.areaName != null) shareText.writeln('📍 ${data.areaName}');
    shareText.writeln('${data.headline}');
    if (data.verdict != null) shareText.writeln(data.verdict);
    shareText.writeln('\nاحسبها مجاناً بتطبيق أمبير — لا تخمّن الكهرباء');

    await Share.shareXFiles([XFile(file.path)], text: shareText.toString());
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذرت المشاركة — حاول مجدداً')),
      );
    }
  } finally {
    overlay.remove();
  }
}

class AmpereReportCard extends StatelessWidget {
  const AmpereReportCard({super.key, required this.data});
  final ReportCardData data;

  Color get _accent => switch (data.alertLevel) {
        TruthAlertLevel.danger => AmpereColors.overload,
        TruthAlertLevel.warn => AmpereColors.warn,
        TruthAlertLevel.ok => AmpereColors.volt,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            const Color(0xFF0A0E16),
            Color.lerp(const Color(0xFF13203A), _accent, .15)!,
          ],
        ),
        border: Border.all(color: _accent.withOpacity(.35), width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.bolt, color: _accent, size: 28),
              const SizedBox(width: 6),
              Text('أمبير',
                  style: TextStyle(
                      color: _accent,
                      fontSize: 20,
                      fontWeight: FontWeight.w800)),
              const Spacer(),
              Text(data.title,
                  style: const TextStyle(
                      color: AmpereColors.darkMuted, fontSize: 13)),
            ],
          ),
          if (data.areaName != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.location_on, size: 14, color: _accent),
                const SizedBox(width: 4),
                Text(data.areaName!,
                    style: TextStyle(color: _accent, fontSize: 12)),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(
            data.headline,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              shadows: [Shadow(color: _accent, blurRadius: 20)],
            ),
          ),
          const SizedBox(height: 6),
          Text(data.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AmpereColors.darkMuted, fontSize: 14)),
          if (data.verdict != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _accent.withOpacity(.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _accent.withOpacity(.3)),
              ),
              child: Text(data.verdict!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: _accent,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ),
          ],
          const SizedBox(height: 14),
          ...data.rows.map((r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                        child: Text(r.$1,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 14))),
                    Text(r.$2,
                        style: TextStyle(
                            color: _accent == AmpereColors.volt
                                ? AmpereColors.charge
                                : _accent,
                            fontSize: 14,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              )),
          const SizedBox(height: 16),
          const Divider(color: Colors.white12),
          const Text('لا تخمّن — احسبها بأمبير ⚡',
              textAlign: TextAlign.center,
              style: TextStyle(color: AmpereColors.volt, fontSize: 13)),
        ],
      ),
    );
  }
}
