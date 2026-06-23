import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'core/utils/logger.dart';
import 'features/admin/data/admin_repository.dart';
import 'features/admin/presentation/cubit/admin_cubit.dart';
import 'features/ampere/presentation/cubit/ampere_cubit.dart';
import 'features/cooling/presentation/cubit/cooling_cubit.dart';
import 'features/directory/data/directory_repository.dart';
import 'features/monitor/presentation/cubit/monitor_cubit.dart';
import 'features/profile/data/profile_repository.dart';
import 'features/profile/presentation/cubit/profile_cubit.dart';
import 'features/shell/app_shell.dart';
import 'features/solar/presentation/cubit/solar_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.error(
        'Flutter', details.exceptionAsString(), details.exception,
        details.stack);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Platform', 'unhandled async error', error, stack);
    return true;
  };

  final profileRepo = await ProfileRepository.create();
  final adminRepo = await AdminRepository.create();
  final directoryRepo = DirectoryRepository(adminRepo);
  runApp(AmpereApp(
    profileRepo: profileRepo,
    adminRepo: adminRepo,
    directoryRepo: directoryRepo,
  ));
}

class AmpereApp extends StatelessWidget {
  const AmpereApp({
    super.key,
    required this.profileRepo,
    required this.adminRepo,
    required this.directoryRepo,
  });

  final ProfileRepository profileRepo;
  final AdminRepository adminRepo;
  final DirectoryRepository directoryRepo;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AdminCubit(adminRepo)),
        BlocProvider(create: (_) => CoolingCubit()),
        BlocProvider(create: (_) => AmpereCubit()),
        BlocProvider(create: (_) => ProfileCubit(profileRepo)..load()),
        BlocProvider(create: (_) => SolarCubit()),
        BlocProvider(create: (_) => MonitorCubit()),
      ],
      child: MaterialApp(
        title: 'أمبير',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: AppShell(directoryRepo: directoryRepo),
      ),
    );
  }
}
