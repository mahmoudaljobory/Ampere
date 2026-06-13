import '../../../core/utils/formatters.dart';

class ApartmentShare {
  const ApartmentShare({
    required this.name,
    required this.loadAmps,
    required this.fairShareIqd,
    required this.sharePercent,
  });

  final String name;
  final double loadAmps;
  final double fairShareIqd;
  final double sharePercent;
}

class BuildingSplitResult {
  const BuildingSplitResult({
    required this.apartments,
    required this.totalLoadAmps,
    required this.generatorAmps,
    required this.monthlyGeneratorCost,
    required this.overload,
    required this.verdict,
  });

  final List<ApartmentShare> apartments;
  final double totalLoadAmps;
  final double generatorAmps;
  final double monthlyGeneratorCost;
  final bool overload;
  final String verdict;
}

/// توزيع عادل لتكلفة مولدة البناية حسب الحمل الفعلي.
class BuildingCalculator {
  BuildingSplitResult calculate({
    required List<(String name, double amps)> apartments,
    required double generatorAmps,
    required double ampPriceMonthly,
  }) {
    final total = apartments.fold(0.0, (s, a) => s + a.$2);
    final monthly = generatorAmps * ampPriceMonthly;
    final shares = apartments.map((a) {
      final pct = total == 0 ? 0.0 : a.$2 / total;
      return ApartmentShare(
        name: a.$1,
        loadAmps: a.$2,
        fairShareIqd: monthly * pct,
        sharePercent: pct * 100,
      );
    }).toList();

    final overload = total > generatorAmps;
    final verdict = overload
        ? '⚠️ حمل البناية ${total.toStringAsFixed(1)} أمبير يتجاوز المولدة — راح يطفي القاطع عند القطع'
        : '✅ التوزيع عادل — كل شقة تدفع حسب سحبها الفعلي';

    return BuildingSplitResult(
      apartments: shares,
      totalLoadAmps: total,
      generatorAmps: generatorAmps,
      monthlyGeneratorCost: monthly,
      overload: overload,
      verdict: verdict,
    );
  }

  static String shareText(BuildingSplitResult r) {
    final buf = StringBuffer('⚡ ورقة مولدة البناية — أمبير\n');
    buf.writeln('المولدة: ${r.generatorAmps.round()} أمبير — ${iqd(r.monthlyGeneratorCost)}/شهر\n');
    for (final a in r.apartments) {
      buf.writeln(
          '${a.name}: ${a.loadAmps.toStringAsFixed(1)} أمبير → ${iqd(a.fairShareIqd)} (${a.sharePercent.toStringAsFixed(0)}%)');
    }
    buf.writeln('\n${r.verdict}');
    return buf.toString();
  }
}
