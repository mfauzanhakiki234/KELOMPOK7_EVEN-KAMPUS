import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/core/services/storage_service.dart';
import 'app/core/theme/app_theme.dart';
import 'app/data/repositories/event_repository.dart';
import 'app/modules/auth/auth_controller.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();

  Get.put(EventRepository(), permanent: true);

  // Daftarkan AuthController sekali di awal & cek token/role tersimpan di Secure Storage.
  final authController = Get.put(AuthController(), permanent: true);
  await authController.checkSession();

  runApp(
    EventKampusApp(
      initialRoute: authController.isLoggedIn.value
          ? authController.homeRouteForRole
          : AppRoutes.login,
    ),
  );
}

class EventKampusApp extends StatelessWidget {
  const EventKampusApp({
    super.key,
    this.initialRoute = AppRoutes.login,
    this.useGoogleFonts = true,
  });

  final String initialRoute;
  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'EventKampus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(useGoogleFonts: useGoogleFonts),
      darkTheme: AppTheme.darkTheme(useGoogleFonts: useGoogleFonts),
      themeMode: StorageService.themeMode,
      initialRoute: initialRoute,
      getPages: AppPages.routes,
    );
  }
}
