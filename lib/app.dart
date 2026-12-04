import 'package:flutter/material.dart';

import 'core/constants/app_strings.dart';
import 'core/routes/app_router.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/home_repository.dart';
import 'data/repositories/notifications_repository.dart';
import 'state/theme_controller.dart';

class San3aApp extends StatelessWidget {
  const San3aApp({
    super.key,
    this.initialRoute = AppRoutes.splash,
    this.homeRepository,
    this.notificationsRepository,
  });

  final String initialRoute;
  final HomeRepository? homeRepository;
  final NotificationsRepository? notificationsRepository;

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = ThemeController.instance;

    return ListenableBuilder(
      listenable: themeController,
      builder: (BuildContext context, _) {
        return MaterialApp(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeController.themeMode,
          initialRoute: initialRoute,
          onGenerateRoute: (RouteSettings settings) => AppRouter.onGenerateRoute(
            settings,
            homeRepository: homeRepository,
            notificationsRepository: notificationsRepository,
          ),
        );
      },
    );
  }
}
