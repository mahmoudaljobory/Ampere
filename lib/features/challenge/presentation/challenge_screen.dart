import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../cooling/presentation/cubit/cooling_cubit.dart';
import '../../profile/presentation/cubit/profile_cubit.dart';
import '../../report/presentation/report_card.dart';
import '../../viral/truth_paper.dart';
import '../domain/summer_challenge.dart';

class ChallengeScreen extends StatelessWidget {
  const ChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileCubit>().state;
    final cooling = context.watch<CoolingCubit>().state;
    final result = SummerChallenge().evaluate(
      totalLoadAmps: profile.totalLoadAmps,
      nationalAmps: profile.nationalAmps,
      generatorAmps: profile.generatorAmps,
      overGenerator: profile.overGenerator,
      nearNationalLimit: profile.nearNationalLimit,
      deviceCount: profile.devices.length,
      monthlyKwh: profile.totalMonthlyKwh,
      hasCoolingCalc: cooling.result != null,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('تحدي 50 درجة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AmpereColors.overload.withOpacity(.2),
                  AmpereColors.volt.withOpacity(.1),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AmpereColors.volt.withOpacity(.3)),
            ),
            child: Column(
              children: [
                Text(result.badge,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800, color: AmpereColors.volt)),
                const SizedBox(height: 8),
                Text('${result.score}%',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w900, color: Colors.white)),
                Text(result.headline,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...result.checks.map((c) => Card(
                child: ListTile(
                  leading: Icon(
                    c.passed ? Icons.check_circle : Icons.cancel,
                    color: c.passed ? AmpereColors.charge : AmpereColors.overload,
                  ),
                  title: Text(c.label,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: c.passed ? null : Text(c.hint),
                ),
              )),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => shareReportCard(
              context,
              TruthPaper.challengeTruth(
                score: result.score,
                badge: result.badge,
                area: 'بغداد',
              ),
            ),
            icon: const Icon(Icons.share),
            label: const Text('شارك شارة الجاهزية'),
          ),
        ],
      ),
    );
  }
}
