import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../booking/presentation/booking_sheet.dart';
import '../domain/listing.dart';
import 'directory_screen.dart' show launchPhone, launchWhatsapp;
import 'widgets/review_section.dart';

class TechnicianDetailScreen extends StatelessWidget {
  const TechnicianDetailScreen({super.key, required this.tech});
  final Technician tech;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tech.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AmpereColors.volt.withOpacity(.15),
              child: const Icon(Icons.engineering,
                  color: AmpereColors.volt, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Flexible(
                        child: Text(tech.specialty.label,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AmpereColors.volt, fontWeight: FontWeight.w700))),
                    if (tech.verified) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.verified, size: 18, color: AmpereColors.volt),
                    ],
                  ]),
                  Text('${tech.yearsExperience} سنوات خبرة — ${tech.areas.join('، ')}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AmpereColors.darkMuted)),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => launchPhone(tech.phone),
                icon: const Icon(Icons.call),
                label: const Text('اتصال'),
              ),
            ),
            if (tech.whatsapp != null) ...[
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => launchWhatsapp(tech.whatsapp!,
                      text: 'السلام عليكم، شفتك بتطبيق أمبير وأحتاج خدمتك...'),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('واتساب'),
                ),
              ),
            ],
          ]),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => BookingSheet(tech: tech),
            ),
            icon: const Icon(Icons.event_available),
            label: const Text('احجز بسعر ثابت'),
          ),
          const SizedBox(height: 20),
          Text('الأسعار المعلنة',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AmpereColors.volt.withOpacity(.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(children: [
              const Icon(Icons.price_check, size: 18, color: AmpereColors.volt),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'أسعار ثابتة معلنة مسبقاً — لا مساومة أو "حسب المزاج" عند الوصول.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ]),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: tech.fixedRates.entries
                  .map((e) => ListTile(
                        title: Text(e.key),
                        trailing: Text(iqd(e.value),
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AmpereColors.charge)),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 20),
          ReviewSection(reviews: tech.reviews, targetName: tech.name),
        ],
      ),
    );
  }
}
