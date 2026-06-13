import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../bill/presentation/bill_screen.dart';
import '../../building/presentation/building_screen.dart';
import '../../challenge/presentation/challenge_screen.dart';
import '../../outage/presentation/outage_map_screen.dart';

/// مركز الأدوات الفايروسية — كل ميزة تحل مشكلة وتُشارك.
class ViralHubScreen extends StatelessWidget {
  const ViralHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أدوات أمبير الذكية')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'كل أداة تولّد «ورقة حقيقة» جاهزة للواتساب — شاركها وخلّي جارك يحسب.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AmpereColors.darkMuted),
          ),
          const SizedBox(height: 16),
          _tool(
            context,
            icon: Icons.receipt_long,
            color: AmpereColors.volt,
            title: 'حاسبة فاتورة الكهرباء',
            subtitle: 'ادخل قراءة العداد — هل فاتورتك منطقية؟',
            screen: const BillScreen(),
          ),
          _tool(
            context,
            icon: Icons.map_outlined,
            color: AmpereColors.charge,
            title: 'خريطة القطع التعاونية',
            subtitle: 'ساعات الوطني في منطقتك — من الجيران',
            screen: const OutageMapScreen(),
          ),
          _tool(
            context,
            icon: Icons.apartment,
            color: AmpereColors.warn,
            title: 'مولدة البناية',
            subtitle: 'توزيع عادل — مين يدفع كم؟',
            screen: const BuildingScreen(),
          ),
          _tool(
            context,
            icon: Icons.whatshot,
            color: AmpereColors.overload,
            title: 'تحدي 50 درجة',
            subtitle: 'هل بيتك جاهز لصيف العراق؟',
            screen: const ChallengeScreen(),
          ),
        ],
      ),
    );
  }

  Widget _tool(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required Widget screen,
  }) =>
      Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withOpacity(.15),
            child: Icon(icon, color: color),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_left),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => screen),
          ),
        ),
      );
}
