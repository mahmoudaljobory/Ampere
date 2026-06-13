import 'package:equatable/equatable.dart';

/// ============ تحجيم منظومة الطاقة الشمسية — معايرة عراقية ============
///
/// المرجعيات:
/// - ساعات الذروة الشمسية في العراق: 5.0–5.8 (نعتمد 5.2 وسطياً)
/// - معامل كفاءة المنظومة: 0.80 (غبار، حرارة، فقد كيبلات وانفرتر)
/// - الحرارة العالية تخفض إنتاج الألواح — محسوبة ضمن المعامل

enum BatteryChemistry {
  lifepo4('ليثيوم LiFePO4', dod: 0.85, cycleLife: 4000, effRoundTrip: 0.95),
  gel('جل / تيوبلار', dod: 0.50, cycleLife: 1200, effRoundTrip: 0.85);

  const BatteryChemistry(this.label,
      {required this.dod, required this.cycleLife, required this.effRoundTrip});
  final String label;
  final double dod; // عمق التفريغ الآمن
  final int cycleLife; // عدد دورات الشحن التقريبي
  final double effRoundTrip; // كفاءة الشحن/التفريغ
}

enum SystemType {
  hybrid('هجين (شمس + بطارية + وطني/مولد)'),
  offgrid('منفصل (شمس + بطارية فقط)'),
  ongrid('ربط مباشر (بدون بطارية — يحتاج شبكة مستقرة)');

  const SystemType(this.label);
  final String label;
}

class SolarInputs extends Equatable {
  const SolarInputs({
    required this.dailyKwh,
    required this.peakLoadW,
    this.backupHours = 8,
    this.panelWatts = 585,
    this.sunHours = 5.2,
    this.battery = BatteryChemistry.lifepo4,
    this.type = SystemType.hybrid,
    this.panelPricePerWattIqd = 200, // أسعار تقديرية قابلة للتعديل
    this.batteryPricePerKwhIqd = 230000,
    this.inverterPricePerKwIqd = 180000,
  });

  final double dailyKwh; // الاستهلاك اليومي المراد تغطيته
  final double peakLoadW; // أعلى حمل لحظي (الأجهزة المشتغلة معاً)
  final double backupHours; // ساعات الاعتماد على البطارية ليلاً/عند القطع
  final double panelWatts; // قدرة اللوح الواحد
  final double sunHours;
  final BatteryChemistry battery;
  final SystemType type;
  final double panelPricePerWattIqd;
  final double batteryPricePerKwhIqd;
  final double inverterPricePerKwIqd;

  @override
  List<Object?> get props =>
      [dailyKwh, peakLoadW, backupHours, panelWatts, battery, type];
}

class SolarResult extends Equatable {
  const SolarResult({
    required this.pvKw,
    required this.panelCount,
    required this.inverterKw,
    required this.batteryKwh,
    required this.batteryUnits48v100ah,
    required this.estimatedCostIqd,
    required this.estimatedMonthlySavingIqd,
    required this.paybackMonths,
    required this.breakdown,
    required this.warnings,
  });

  final double pvKw; // قدرة الألواح الكلية
  final int panelCount;
  final double inverterKw; // مقاس الانفرتر من مقاسات السوق
  final double batteryKwh; // سعة بنك البطاريات
  final int batteryUnits48v100ah; // عدد بطاريات 48V/100Ah (5.12 كواط·س)
  final double estimatedCostIqd;
  final double estimatedMonthlySavingIqd;
  final double paybackMonths;
  final List<String> breakdown;
  final List<String> warnings;

  @override
  List<Object?> get props => [pvKw, panelCount, inverterKw, batteryKwh];
}

class SolarCalculator {
  static const double systemEfficiency = 0.80;
  static const List<double> inverterSizes = [1.5, 3, 3.6, 5, 6, 8, 10, 12, 15];
  static const double batteryUnitKwh = 5.12; // 48V × 100Ah ÷ 1000

  SolarResult calculate(SolarInputs i,
      {double generatorAmpPriceIqd = 12000, double nationalKwhPriceIqd = 60}) {
    final breakdown = <String>[];
    final warnings = <String>[];

    // 1) الألواح
    final pvKw = i.dailyKwh / (i.sunHours * systemEfficiency);
    final panelCount = (pvKw * 1000 / i.panelWatts).ceil();
    final actualPvKw = panelCount * i.panelWatts / 1000;
    breakdown.add(
        'الألواح: ${i.dailyKwh.toStringAsFixed(1)} كواط·س ÷ (${i.sunHours} ساعة شمس × 80% كفاءة) = ${pvKw.toStringAsFixed(1)} كيلوواط ← $panelCount لوح ${i.panelWatts.round()} واط');

    // 2) الانفرتر: أعلى حمل لحظي + هامش 25% لتيارات الإقلاع
    final neededKw = i.peakLoadW * 1.25 / 1000;
    final inverterKw = inverterSizes.firstWhere((s) => s >= neededKw,
        orElse: () => inverterSizes.last);
    breakdown.add(
        'الانفرتر: حمل ${i.peakLoadW.round()} واط × 1.25 هامش إقلاع = ${neededKw.toStringAsFixed(1)} ← انفرتر $inverterKw كيلوواط');
    if (neededKw > inverterSizes.last) {
      warnings.add('حملك يتجاوز أكبر مقاس منزلي — قد تحتاج توزيع المنظومة أو ترشيد الذروة');
    }

    // 3) البطاريات
    double batteryKwh = 0;
    int units = 0;
    if (i.type != SystemType.ongrid) {
      final backupKwh = i.dailyKwh * (i.backupHours / 24);
      batteryKwh = backupKwh / i.battery.dod / i.battery.effRoundTrip;
      units = (batteryKwh / batteryUnitKwh).ceil();
      breakdown.add(
          'البطاريات: ${backupKwh.toStringAsFixed(1)} كواط·س احتياط ÷ ${(i.battery.dod * 100).round()}% تفريغ ÷ ${(i.battery.effRoundTrip * 100).round()}% كفاءة = ${batteryKwh.toStringAsFixed(1)} كواط·س ← $units بطارية ليثيوم 48V/100Ah');
      if (i.battery == BatteryChemistry.gel) {
        warnings.add(
            'بطاريات الجل أرخص شراءً لكن عمرها ${i.battery.cycleLife} دورة مقابل ${BatteryChemistry.lifepo4.cycleLife} لليثيوم — كلفتها أعلى على المدى البعيد');
      }
    } else {
      breakdown.add('منظومة ربط مباشر: بدون بطاريات — لا تعمل أثناء انقطاع الشبكة');
      warnings.add('الربط المباشر غير عملي مع واقع القطع في العراق إلا كمكمل');
    }

    // 4) الكلفة التقديرية
    final cost = actualPvKw * 1000 * i.panelPricePerWattIqd +
        batteryKwh * i.batteryPricePerKwhIqd +
        inverterKw * i.inverterPricePerKwIqd +
        // هيكل تثبيت + كيبلات + قواطع + أجور تنصيب ≈ 15%
        0.15 *
            (actualPvKw * 1000 * i.panelPricePerWattIqd +
                batteryKwh * i.batteryPricePerKwhIqd +
                inverterKw * i.inverterPricePerKwIqd);

    // 5) التوفير الشهري: استغناء عن أمبيرات مولدة + حصة وطني
    final genAmpsReplaced = (i.peakLoadW / 220).ceil();
    final monthlySaving = genAmpsReplaced * generatorAmpPriceIqd +
        i.dailyKwh * 30 * 0.5 * nationalKwhPriceIqd;
    final payback = monthlySaving > 0 ? cost / monthlySaving : 0.0;
    breakdown.add(
        'التوفير: إلغاء $genAmpsReplaced أمبير مولدة + نصف استهلاك الوطني ≈ ${monthlySaving.round()} دينار شهرياً');

    return SolarResult(
      pvKw: actualPvKw,
      panelCount: panelCount,
      inverterKw: inverterKw,
      batteryKwh: batteryKwh,
      batteryUnits48v100ah: units,
      estimatedCostIqd: cost,
      estimatedMonthlySavingIqd: monthlySaving,
      paybackMonths: payback,
      breakdown: breakdown,
      warnings: warnings,
    );
  }
}

/// ============ المحتوى التعليمي — دليل الشمسية المبسط ============

class SolarGuideItem {
  const SolarGuideItem(this.title, this.body, {this.tip});
  final String title;
  final String body;
  final String? tip;
}

const solarGuide = <SolarGuideItem>[
  SolarGuideItem(
    'الألواح الشمسية',
    'النوعان السائدان: Mono (أسود، كفاءة أعلى، الأفضل للمساحات الصغيرة) و Bifacial (وجهين، يكسب 5-15% إضافية فوق الأسطح الفاتحة). المقاسات الشائعة بالسوق: 550-720 واط للوح. العمر الافتراضي 25 سنة مع فقد إنتاج ~0.5% سنوياً.',
    tip: 'الغبار العراقي يخفض الإنتاج حتى 20% — غسل الألواح كل أسبوعين صيفاً يسترد هذا الفقد.',
  ),
  SolarGuideItem(
    'الانفرترات',
    'الهجين (Hybrid) هو الأنسب للعراق: يدمج الشمس والبطارية والوطني والمولد ويبدّل بينها تلقائياً. الماركات المنتشرة: Deye وGrowatt وMUST وVoltronic. مواصفة حاسمة: تيار شحن MPPT العالي يعني استفادة أكبر من ألواحك.',
    tip: 'اختر انفرتراً بقدرة أعلى من حملك بـ 25% على الأقل — تيار إقلاع المكيفات يضرب 3 أضعاف.',
  ),
  SolarGuideItem(
    'البطاريات',
    'ليثيوم LiFePO4 هي المعيار الحالي: تفريغ آمن حتى 85-90%، عمر 4000+ دورة (10+ سنوات)، ولا تحتاج صيانة. الجل/التيوبلار أرخص ابتداءً لكن تفريغها الآمن 50% فقط وعمرها ثلث الليثيوم. المقاس الشائع: 48V/100Ah = 5.12 كواط·س.',
    tip: 'بطارية الليثيوم تكره حرارة الصيف المباشرة — ركّبها بمكان مظلل ومهوّى يطيل عمرها سنوات.',
  ),
  SolarGuideItem(
    'منظم الشحن والحمايات',
    'في الانفرترات الهجينة منظم MPPT مدمج. لا تتهاون بالقواطع: قاطع DC بين الألواح والانفرتر، قاطع للبطارية، وأرضي (Earthing) للمنظومة كلها. الكيبلات بمقطع مناسب للتيار — كيبل رفيع يعني حريقاً محتملاً.',
    tip: 'مانعة الصواعق (Surge Protector) بـ DC تحمي انفرتراً بملايين — لا تتجاوزها.',
  ),
  SolarGuideItem(
    'التوجيه والتركيب',
    'في العراق: الألواح تواجه الجنوب بميل 30-33 درجة للإنتاج السنوي الأمثل. صيفياً يمكن خفض الميل لـ 15 درجة لزيادة إنتاج الذروة. اترك مسافة تهوية 10+ سم تحت الألواح — اللوح الحامي ينتج أقل.',
    tip: 'ظل بسيط على زاوية لوح واحد قد يخفض إنتاج السلسلة كلها — افحص مسار الظل قبل التثبيت.',
  ),
];
