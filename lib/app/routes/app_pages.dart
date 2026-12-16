import 'package:get/get.dart';

import '../core/middleware/auth_middleware.dart';
import '../data/models/user_role.dart';
import '../modules/admin/admin_dashboard_page.dart';
import '../modules/auth/login_page.dart';
import '../modules/auth/register_page.dart';
import '../modules/event_detail/event_detail_page.dart';
import '../modules/event_list/event_list_binding.dart';
import '../modules/event_list/event_list_page.dart';
import '../modules/organizer/create_event_page.dart';
import '../modules/organizer/organizer_dashboard_page.dart';
import '../modules/settings/settings_binding.dart';
import '../modules/settings/settings_page.dart';
import '../modules/user/user_home_page.dart';
import 'app_routes.dart';

/// Registrasi seluruh named routes, bindings, role middleware, dan transisi halaman GetX.
class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> routes = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      middlewares: [GuestMiddleware()],
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 260),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
      middlewares: [GuestMiddleware()],
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 280),
    ),
    GetPage(
      name: AppRoutes.adminHome,
      page: () => const AdminDashboardPage(),
      middlewares: [RoleMiddleware([UserRole.admin])],
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 280),
    ),
    GetPage(
      name: AppRoutes.organizerHome,
      page: () => const OrganizerDashboardPage(),
      middlewares: [RoleMiddleware([UserRole.penyelenggara])],
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 280),
    ),
    GetPage(
      name: AppRoutes.createEvent,
      page: () => const CreateEventPage(),
      middlewares: [
        RoleMiddleware([UserRole.admin, UserRole.penyelenggara]),
      ],
      transition: Transition.downToUp,
      transitionDuration: const Duration(milliseconds: 280),
    ),
    GetPage(
      name: AppRoutes.userHome,
      page: () => const UserHomePage(),
      middlewares: [RoleMiddleware([UserRole.pengguna])],
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 280),
    ),
    GetPage(
      name: AppRoutes.events,
      page: () => const EventListPage(),
      binding: EventListBinding(),
      middlewares: [AuthMiddleware()],
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.eventDetail,
      page: () => const EventDetailPage(),
      middlewares: [AuthMiddleware()],
      transition: Transition.downToUp,
      transitionDuration: const Duration(milliseconds: 320),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsPage(),
      binding: SettingsBinding(),
      middlewares: [AuthMiddleware()],
      transition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 300),
    ),
  ];
}
