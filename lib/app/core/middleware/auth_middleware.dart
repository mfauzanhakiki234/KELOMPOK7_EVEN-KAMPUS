import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../data/models/user_role.dart';
import '../../modules/auth/auth_controller.dart';
import '../../routes/app_routes.dart';

/// Middleware GetX untuk melindungi halaman agar hanya bisa diakses jika sudah login.
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final authController = Get.find<AuthController>();
    return authController.isLoggedIn.value
        ? null
        : const RouteSettings(name: AppRoutes.login);
  }
}

/// Middleware untuk membatasi akses halaman hanya untuk role tertentu.
class RoleMiddleware extends GetMiddleware {
  RoleMiddleware(this.allowedRoles);

  final List<UserRole> allowedRoles;

  @override
  int? get priority => 2;

  @override
  RouteSettings? redirect(String? route) {
    final authController = Get.find<AuthController>();
    if (!authController.isLoggedIn.value) {
      return const RouteSettings(name: AppRoutes.login);
    }
    if (!allowedRoles.contains(authController.userRole.value)) {
      return RouteSettings(name: authController.homeRouteForRole);
    }
    return null;
  }
}

/// Middleware untuk mencegah pengguna yang sudah login kembali ke Login/Register.
class GuestMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final authController = Get.find<AuthController>();
    return authController.isLoggedIn.value
        ? RouteSettings(name: authController.homeRouteForRole)
        : null;
  }
}
