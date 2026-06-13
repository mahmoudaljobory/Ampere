import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../admin/domain/admin_models.dart';
import '../admin/presentation/cubit/admin_cubit.dart';
import '../admin/utils/secret_admin_entry.dart';
import '../ampere/presentation/ampere_screen.dart';
import '../cooling/presentation/cooling_screen.dart';
import '../directory/data/directory_repository.dart';
import '../directory/presentation/directory_screen.dart';
import '../profile/presentation/profile_screen.dart';
import '../scanner/presentation/scanner_screen.dart';
import '../solar/presentation/solar_screen.dart';
import '../../core/theme/app_theme.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.directoryRepo});
  final DirectoryRepository directoryRepo;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _visibleIndex = 0;
  final _secretEntry = SecretAdminEntry();

  static const _logicalTabs = [
    (AppFeature.cooling, 'التبريد', Icons.ac_unit_outlined, Icons.ac_unit),
    (AppFeature.ampere, 'الأمبير', Icons.bolt_outlined, Icons.bolt),
    (AppFeature.solar, 'الشمسية', Icons.solar_power_outlined, Icons.solar_power),
    (AppFeature.directory, 'الدليل', Icons.storefront_outlined, Icons.storefront),
    (AppFeature.profile, 'بيتي', Icons.home_outlined, Icons.home),
  ];

  int _logicalIndex(List<(AppFeature, String, IconData, IconData)> visible) {
    if (_visibleIndex >= visible.length) return 0;
    final feature = visible[_visibleIndex].$1;
    return _logicalTabs.indexWhere((t) => t.$1 == feature);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, admin) {
        final cubit = context.read<AdminCubit>();
        final visible = _logicalTabs
            .where((t) => admin.isFeatureEnabled(t.$1))
            .toList();

        if (visible.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('جميع الميزات معطّلة من لوحة الأدمن')),
          );
        }

        if (_visibleIndex >= visible.length) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _visibleIndex = 0);
          });
        }

        final screens = visible.map((t) => _screenFor(t.$1)).toList();
        final logicalIdx = _logicalIndex(visible);
        final showScannerFab = admin.isFeatureEnabled(AppFeature.scanner) &&
            logicalIdx < 3;

        return Scaffold(
          body: IndexedStack(
            index: _visibleIndex.clamp(0, screens.length - 1),
            children: screens,
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          floatingActionButton: showScannerFab
              ? FloatingActionButton(
                  heroTag: 'ampere-shell-scanner-fab',
                  tooltip: 'عين أمبير — صوّر لوحة أي جهاز',
                  backgroundColor: const Color(0xFF03252B),
                  foregroundColor: const Color(0xFF00E5FF),
                  shape: const CircleBorder(
                      side: BorderSide(color: Color(0xFF00E5FF), width: 1.5)),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const ScannerScreen()),
                  ),
                  child: const Icon(Icons.center_focus_strong),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _visibleIndex.clamp(0, visible.length - 1),
            onDestinationSelected: (i) {
              final logical = _logicalTabs.indexWhere(
                  (t) => t.$1 == visible[i].$1);
              _secretEntry.onTabSelected(context, logical);
              setState(() => _visibleIndex = i);
            },
            destinations: [
              for (final t in visible)
                NavigationDestination(
                  icon: Icon(t.$3),
                  selectedIcon: Icon(t.$4),
                  label: t.$2,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _screenFor(AppFeature feature) {
    return switch (feature) {
      AppFeature.cooling => const CoolingScreen(),
      AppFeature.ampere => const AmpereScreen(),
      AppFeature.solar => const SolarScreen(),
      AppFeature.directory =>
        DirectoryScreen(repository: widget.directoryRepo),
      AppFeature.profile => const ProfileScreen(),
      _ => _disabledPlaceholder(feature.label),
    };
  }

  Widget _disabledPlaceholder(String name) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline,
                size: 48, color: AmpereColors.darkMuted),
            const SizedBox(height: 12),
            Text('ميزة «$name» معطّلة حالياً'),
          ],
        ),
      );
}
