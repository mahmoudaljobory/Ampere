import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/listing.dart';
import 'directory_screen.dart' show launchPhone, launchWhatsapp, launchMap;
import 'widgets/review_section.dart';

class ListingDetailScreen extends StatelessWidget {
  const ListingDetailScreen({super.key, required this.listing});
  final Listing listing;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(listing.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(children: [
            Expanded(
              child: Text(listing.category.label,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: AmpereColors.volt, fontWeight: FontWeight.w700)),
            ),
            if (listing.verified)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AmpereColors.volt.withOpacity(.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AmpereColors.volt.withOpacity(.4)),
                ),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.verified, size: 14, color: AmpereColors.volt),
                  SizedBox(width: 4),
                  Text('معرض موثّق',
                      style: TextStyle(fontSize: 12, color: AmpereColors.volt)),
                ]),
              ),
          ]),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _infoRow(context, Icons.location_on_outlined, listing.address),
                  _infoRow(context, Icons.access_time, listing.openHours),
                  _infoRow(context, Icons.payments_outlined,
                      'مستوى الأسعار: ${listing.priceLabel}'),
                  if (listing.brands.isNotEmpty)
                    _infoRow(context, Icons.sell_outlined,
                        'الماركات: ${listing.brands.join('، ')}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => launchPhone(listing.phone),
                icon: const Icon(Icons.call),
                label: const Text('اتصال'),
              ),
            ),
            if (listing.whatsapp != null) ...[
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => launchWhatsapp(listing.whatsapp!,
                      text: 'السلام عليكم، شفتكم بتطبيق أمبير...'),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('واتساب'),
                ),
              ),
            ],
          ]),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () =>
                launchMap(listing.latitude, listing.longitude, listing.name),
            icon: const Icon(Icons.map_outlined),
            label: const Text('فتح في خرائط Google'),
          ),
          const SizedBox(height: 20),
          ReviewSection(reviews: listing.reviews, targetName: listing.name),
        ],
      ),
    );
  }

  Widget _infoRow(BuildContext context, IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Icon(icon, size: 18, color: AmpereColors.darkMuted),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ]),
      );
}
