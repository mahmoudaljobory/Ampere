import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../directory/domain/listing.dart';
import '../domain/admin_models.dart';
import 'cubit/admin_cubit.dart';

/// لوحة تحكم الأدمن — صلاحيات مطلقة على التطبيق.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        backgroundColor: const Color(0xFF010F12),
        appBar: AppBar(
          title: const Text('لوحة تحكم أمبير'),
          backgroundColor: const Color(0xFF03252B),
          actions: [
            IconButton(
              tooltip: 'تسجيل الخروج',
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await context.read<AdminCubit>().logout();
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.dashboard), text: 'نظرة عامة'),
              Tab(icon: Icon(Icons.toggle_on), text: 'الميزات'),
              Tab(icon: Icon(Icons.view_carousel), text: 'البنرات'),
              Tab(icon: Icon(Icons.campaign), text: 'المحتوى'),
              Tab(icon: Icon(Icons.storefront), text: 'الدليل'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OverviewTab(),
            _FeaturesTab(),
            _BannersTab(),
            _ContentTab(),
            _DirectoryTab(),
          ],
        ),
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final cubit = context.read<AdminCubit>();
        final enabled =
            state.featureFlags.values.where((v) => v).length;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _statCard(
              context,
              'الميزات المفعّلة',
              '$enabled / ${AppFeature.values.length}',
              Icons.apps,
              AmpereColors.volt,
            ),
            _statCard(
              context,
              'البنرات النشطة',
              '${state.banners.where((b) => b.active).length}',
              Icons.view_carousel,
              AmpereColors.charge,
            ),
            _statCard(
              context,
              'المعارض',
              '${cubit.listings.length}',
              Icons.store,
              AmpereColors.warn,
            ),
            _statCard(
              context,
              'الفنيون',
              '${cubit.technicians.length}',
              Icons.build,
              Colors.purpleAccent,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('صلاحيات الأدمن',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    const Text(
                      '• تفعيل/إيقاف أي ميزة في التطبيق\n'
                      '• إضافة وتعديل وحذف البنرات الإعلانية\n'
                      '• نشر محتوى ترويجي وإعلانات\n'
                      '• منح/سحب توثيق المعارض والفنيين\n'
                      '• تحديد أولوية الظهور (مُختار / موثّق)\n'
                      '• إضافة معارض ومكاتب جديدة',
                      style: TextStyle(height: 1.6),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () =>
                          cubit.setAllFeatures(true),
                      icon: const Icon(Icons.check_circle),
                      label: const Text('تفعيل كل الميزات'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard(BuildContext context, String label, String value,
          IconData icon, Color color) =>
      Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withOpacity(.15),
            child: Icon(icon, color: color),
          ),
          title: Text(label),
          trailing: Text(value,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800, color: color)),
        ),
      );
}

class _FeaturesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final cubit = context.read<AdminCubit>();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => cubit.setAllFeatures(true),
                  child: const Text('تفعيل الكل'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => cubit.setAllFeatures(false),
                  child: const Text('إيقاف الكل'),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            ...AppFeature.values.map((f) => Card(
                  child: SwitchListTile(
                    title: Text(f.label),
                    subtitle: Text(f.key,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AmpereColors.darkMuted)),
                    value: state.isFeatureEnabled(f),
                    activeColor: AmpereColors.volt,
                    onChanged: (v) => cubit.setFeature(f, v),
                  ),
                )),
          ],
        );
      },
    );
  }
}

class _BannersTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final cubit = context.read<AdminCubit>();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ElevatedButton.icon(
              onPressed: () => _showBannerEditor(context, cubit),
              icon: const Icon(Icons.add),
              label: const Text('بنر إعلاني جديد'),
            ),
            const SizedBox(height: 12),
            ...state.banners.map((b) => Card(
                  child: ListTile(
                    title: Text(b.title),
                    subtitle: Text(
                        '${b.subtitle}\nالمواضع: ${b.placements.join('، ')}'),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: b.active,
                          onChanged: (v) =>
                              cubit.updateBanner(b.copyWith(active: v)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () =>
                              _showBannerEditor(context, cubit, existing: b),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: AmpereColors.overload),
                          onPressed: () => cubit.removeBanner(b.id),
                        ),
                      ],
                    ),
                  ),
                )),
          ],
        );
      },
    );
  }

  void _showBannerEditor(
    BuildContext context,
    AdminCubit cubit, {
    PromoBanner? existing,
  }) {
    final title = TextEditingController(text: existing?.title ?? '');
    final subtitle = TextEditingController(text: existing?.subtitle ?? '');
    final action = TextEditingController(text: existing?.actionLabel ?? '');
    var priority = (existing?.priority ?? 0).toDouble();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: StatefulBuilder(
          builder: (ctx, setS) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(existing == null ? 'بنر جديد' : 'تعديل البنر',
                  style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 12),
              TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'العنوان')),
              TextField(
                  controller: subtitle,
                  decoration: const InputDecoration(labelText: 'النص الفرعي')),
              TextField(
                  controller: action,
                  decoration:
                      const InputDecoration(labelText: 'نص الزر (اختياري)')),
              Text('الأولوية: ${priority.round()}'),
              Slider(
                value: priority,
                min: 0,
                max: 100,
                divisions: 20,
                onChanged: (v) => setS(() => priority = v),
              ),
              ElevatedButton(
                onPressed: () {
                  final banner = PromoBanner(
                    id: existing?.id ??
                        'b_${DateTime.now().millisecondsSinceEpoch}',
                    title: title.text.trim(),
                    subtitle: subtitle.text.trim(),
                    actionLabel: action.text.trim().isEmpty
                        ? null
                        : action.text.trim(),
                    placements: existing?.placements ??
                        const ['global', 'cooling'],
                    priority: priority.round(),
                    active: existing?.active ?? true,
                  );
                  if (existing == null) {
                    cubit.addBanner(banner);
                  } else {
                    cubit.updateBanner(banner);
                  }
                  Navigator.pop(ctx);
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContentTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final cubit = context.read<AdminCubit>();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ElevatedButton.icon(
              onPressed: () => _showAnnouncementEditor(context, cubit),
              icon: const Icon(Icons.add),
              label: const Text('محتوى ترويجي جديد'),
            ),
            const SizedBox(height: 12),
            ...state.announcements.map((a) => Card(
                  child: ListTile(
                    title: Text(a.title),
                    subtitle: Text(a.body, maxLines: 3),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: a.active,
                          onChanged: (v) =>
                              cubit.updateAnnouncement(a.copyWith(active: v)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: AmpereColors.overload),
                          onPressed: () => cubit.removeAnnouncement(a.id),
                        ),
                      ],
                    ),
                  ),
                )),
          ],
        );
      },
    );
  }

  void _showAnnouncementEditor(BuildContext context, AdminCubit cubit) {
    final title = TextEditingController();
    final body = TextEditingController();
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'العنوان')),
            TextField(
                controller: body,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'المحتوى')),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                cubit.addAnnouncement(PromoAnnouncement(
                  id: 'ann_${DateTime.now().millisecondsSinceEpoch}',
                  title: title.text.trim(),
                  body: body.text.trim(),
                ));
                Navigator.pop(ctx);
              },
              child: const Text('نشر'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DirectoryTab extends StatefulWidget {
  @override
  State<_DirectoryTab> createState() => _DirectoryTabState();
}

class _DirectoryTabState extends State<_DirectoryTab>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'المعارض'),
            Tab(text: 'الفنيون'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tab,
            children: [
              _ListingsAdmin(),
              _TechniciansAdmin(),
            ],
          ),
        ),
      ],
    );
  }
}

class _ListingsAdmin extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final cubit = context.read<AdminCubit>();
        final items = [...cubit.listings]
          ..sort((a, b) => b.priority.compareTo(a.priority));
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            ElevatedButton.icon(
              onPressed: () => _addListing(context, cubit),
              icon: const Icon(Icons.add_business),
              label: const Text('إضافة معرض'),
            ),
            const SizedBox(height: 8),
            ...items.map((l) => _ListingAdminCard(listing: l)),
          ],
        );
      },
    );
  }

  void _addListing(BuildContext context, AdminCubit cubit) {
    cubit.saveListing(Listing(
      id: 'l_${DateTime.now().millisecondsSinceEpoch}',
      name: 'معرض جديد',
      category: BusinessCategory.cooling,
      address: 'بغداد',
      latitude: 33.315,
      longitude: 44.366,
      phone: '07xxxxxxxxx',
    ));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('أُضيف معرض — عدّل بياناته من البطاقة')),
    );
  }
}

class _ListingAdminCard extends StatelessWidget {
  const _ListingAdminCard({required this.listing});
  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AdminCubit>();
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(listing.name,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
                if (listing.featured)
                  const _Badge('مُختار', AmpereColors.warn),
                if (listing.verified)
                  const _Badge('موثّق', AmpereColors.volt),
              ],
            ),
            Text(listing.category.label,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AmpereColors.darkMuted)),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('موثّق (اشتراك)'),
              value: listing.verified,
              onChanged: (v) => cubit.setListingVerified(listing.id, v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('مُختار (أولوية ظهور)'),
              value: listing.featured,
              onChanged: (v) => cubit.setListingFeatured(listing.id, v),
            ),
            Text('أولوية الظهور: ${listing.priority}'),
            Slider(
              value: listing.priority.toDouble(),
              min: 0,
              max: 100,
              divisions: 20,
              label: '${listing.priority}',
              onChanged: (v) =>
                  cubit.setListingPriority(listing.id, v.round()),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => cubit.deleteListing(listing.id),
                icon: const Icon(Icons.delete, color: AmpereColors.overload),
                label: const Text('حذف',
                    style: TextStyle(color: AmpereColors.overload)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TechniciansAdmin extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final cubit = context.read<AdminCubit>();
        final items = [...cubit.technicians]
          ..sort((a, b) => b.priority.compareTo(a.priority));
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            ElevatedButton.icon(
              onPressed: () {
                cubit.saveTechnician(Technician(
                  id: 't_${DateTime.now().millisecondsSinceEpoch}',
                  name: 'فني جديد',
                  specialty: BusinessCategory.cooling,
                  phone: '07xxxxxxxxx',
                  fixedRates: const {'صيانة سبلت': 50000},
                ));
              },
              icon: const Icon(Icons.person_add),
              label: const Text('إضافة فني'),
            ),
            const SizedBox(height: 8),
            ...items.map((t) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                                child: Text(t.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700))),
                            if (t.verified)
                              const _Badge('موثّق', AmpereColors.volt),
                          ],
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('فني موثّق'),
                          value: t.verified,
                          onChanged: (v) =>
                              cubit.setTechnicianVerified(t.id, v),
                        ),
                        Text('أولوية: ${t.priority}'),
                        Slider(
                          value: t.priority.toDouble(),
                          min: 0,
                          max: 100,
                          divisions: 20,
                          onChanged: (v) =>
                              cubit.setTechnicianPriority(t.id, v.round()),
                        ),
                        TextButton.icon(
                          onPressed: () => cubit.deleteTechnician(t.id),
                          icon: const Icon(Icons.delete,
                              color: AmpereColors.overload),
                          label: const Text('حذف',
                              style:
                                  TextStyle(color: AmpereColors.overload)),
                        ),
                      ],
                    ),
                  ),
                )),
          ],
        );
      },
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.label, this.color);
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(left: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withOpacity(.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(.5)),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 11, color: color, fontWeight: FontWeight.w700)),
      );
}
