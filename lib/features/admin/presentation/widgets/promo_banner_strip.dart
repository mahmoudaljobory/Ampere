import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/admin_models.dart';
import '../cubit/admin_cubit.dart';

/// شريط البنرات الإعلانية — يُتحكم به من لوحة الأدمن.
class PromoBannerStrip extends StatelessWidget {
  const PromoBannerStrip({super.key, this.placement = 'global'});
  final String placement;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      buildWhen: (a, b) => a.banners != b.banners,
      builder: (context, state) {
        final banners = state.activeBannersFor(placement);
        if (banners.isEmpty) return const SizedBox.shrink();
        return Column(
          children: banners
              .map((b) => _BannerTile(banner: b))
              .toList(),
        );
      },
    );
  }
}

class _BannerTile extends StatelessWidget {
  const _BannerTile({required this.banner});
  final PromoBanner banner;

  Color _hex(String hex) {
    final h = hex.replaceFirst('#', '');
    final value = int.tryParse('FF$h', radix: 16);
    if (value == null) return const Color(0xFF000000);
    return Color(value);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _hex(banner.backgroundHex),
            _hex(banner.backgroundHex).withOpacity(.7),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _hex(banner.accentHex).withOpacity(.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.bolt, color: _hex(banner.accentHex), size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  banner.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: _hex(banner.accentHex),
                  ),
                ),
                if (banner.subtitle.isNotEmpty)
                  Text(
                    banner.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: _hex(banner.accentHex).withOpacity(.8),
                    ),
                  ),
              ],
            ),
          ),
          if (banner.actionLabel != null)
            TextButton(
              onPressed: () {},
              child: Text(banner.actionLabel!,
                  style: TextStyle(color: _hex(banner.accentHex))),
            ),
        ],
      ),
    );
  }
}

/// شريط الإعلانات الترويجية.
class PromoAnnouncementStrip extends StatelessWidget {
  const PromoAnnouncementStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      buildWhen: (a, b) => a.announcements != b.announcements,
      builder: (context, state) {
        final items = state.announcements.where((a) => a.active).toList()
          ..sort((a, b) => b.priority.compareTo(a.priority));
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          children: items
              .map((a) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AmpereColors.volt.withOpacity(.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AmpereColors.volt.withOpacity(.25)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.title,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AmpereColors.volt)),
                        const SizedBox(height: 4),
                        Text(a.body,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ))
              .toList(),
        );
      },
    );
  }
}
