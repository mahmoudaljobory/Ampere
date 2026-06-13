import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../admin/domain/admin_models.dart';
import '../../admin/presentation/cubit/admin_cubit.dart';
import '../data/directory_repository.dart';
import '../domain/listing.dart';
import 'cubit/directory_cubit.dart';
import 'listing_detail_screen.dart';
import 'technician_detail_screen.dart';

Future<void> launchPhone(String phone) async {
  final uri = Uri.parse('tel:$phone');
  if (await canLaunchUrl(uri)) await launchUrl(uri);
}

Future<void> launchWhatsapp(String phone, {String? text}) async {
  final msg = text != null ? '?text=${Uri.encodeComponent(text)}' : '';
  final uri = Uri.parse('https://wa.me/$phone$msg');
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

Future<void> launchMap(double lat, double lng, String label) async {
  final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng');
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class DirectoryScreen extends StatelessWidget {
  const DirectoryScreen({super.key, required this.repository});
  final DirectoryRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DirectoryCubit(repository)..refresh(),
      child: BlocListener<AdminCubit, AdminState>(
        listener: (context, _) =>
            context.read<DirectoryCubit>().refresh(),
        child: const _DirectoryView(),
      ),
    );
  }
}

class _DirectoryView extends StatelessWidget {
  const _DirectoryView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('دليل المعارض والفنيين')),
      body: BlocBuilder<DirectoryCubit, DirectoryState>(
        builder: (context, state) {
          final cubit = context.read<DirectoryCubit>();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  onChanged: cubit.setQuery,
                  decoration: InputDecoration(
                    hintText: state.tab == DirectoryTab.listings
                        ? 'ابحث عن معرض أو ماركة أو منطقة...'
                        : 'ابحث عن فني أو منطقة...',
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),
              SegmentedButton<DirectoryTab>(
                segments: const [
                  ButtonSegment(
                      value: DirectoryTab.listings,
                      label: Text('المعارض'),
                      icon: Icon(Icons.storefront_outlined)),
                  ButtonSegment(
                      value: DirectoryTab.technicians,
                      label: Text('الفنيون'),
                      icon: Icon(Icons.build_outlined)),
                ],
                selected: {state.tab},
                onSelectionChanged: (s) => cubit.setTab(s.first),
              ),
              const SizedBox(height: 8),
              _CategoryChips(
                  selected: state.category, onPick: cubit.setCategory),
              const SizedBox(height: 4),
              Expanded(
                child: state.loading
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: AmpereColors.volt))
                    : state.tab == DirectoryTab.listings
                        ? _ListingsList(items: state.listings)
                        : _TechniciansList(items: state.technicians),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onPick});
  final BusinessCategory? selected;
  final void Function(BusinessCategory?) onPick;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          FilterChip(
            label: const Text('الكل'),
            selected: selected == null,
            onSelected: (_) => onPick(null),
          ),
          const SizedBox(width: 6),
          for (final c in BusinessCategory.values)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: FilterChip(
                label: Text(c.label),
                selected: selected == c,
                onSelected: (_) => onPick(c),
              ),
            ),
        ],
      ),
    );
  }
}

class _ListingsList extends StatelessWidget {
  const _ListingsList({required this.items});
  final List<Listing> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text('لا توجد نتائج'));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final l = items[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ListingDetailScreen(listing: l)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(l.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      if (l.featured) _badge('مُختار', AmpereColors.warn),
                      if (l.verified) _badge('موثّق', AmpereColors.volt),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(l.address,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AmpereColors.darkMuted)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.star,
                          size: 16,
                          color: l.avgRating > 0
                              ? AmpereColors.warn
                              : AmpereColors.darkMuted),
                      const SizedBox(width: 4),
                      Text(l.avgRating > 0
                          ? l.avgRating.toStringAsFixed(1)
                          : 'جديد'),
                      const SizedBox(width: 12),
                      Text(l.priceLabel,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AmpereColors.charge)),
                      const Spacer(),
                      Text(l.category.label,
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TechniciansList extends StatelessWidget {
  const _TechniciansList({required this.items});
  final List<Technician> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text('لا توجد نتائج'));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final t = items[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => TechnicianDetailScreen(tech: t)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(t.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      if (t.verified) _badge('فني موثّق', AmpereColors.volt),
                    ],
                  ),
                  Text(t.specialty.label,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AmpereColors.volt)),
                  const SizedBox(height: 6),
                  Text('المناطق: ${t.areas.join('، ')}',
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 16, color: AmpereColors.warn),
                      const SizedBox(width: 4),
                      Text(t.avgRating > 0
                          ? t.avgRating.toStringAsFixed(1)
                          : 'جديد'),
                      const SizedBox(width: 12),
                      Text('${t.yearsExperience} سنوات خبرة',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

Widget _badge(String label, Color color) => Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(.4)),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 11, color: color, fontWeight: FontWeight.w700)),
    );
