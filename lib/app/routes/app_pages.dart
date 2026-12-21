import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../modules/auth/auth_controller.dart';
import '../modules/auth/login_view.dart';
import '../modules/auth/splash_view.dart';
import 'app_routes.dart';

// Middleware: wajib login
class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();
    if (!auth.isLoggedIn) return const RouteSettings(name: AppRoutes.login);
    return null;
  }
}

// Middleware: batasi halaman berdasarkan role pengguna
class RoleMiddleware extends GetMiddleware {
  final String requiredRole;
  RoleMiddleware(this.requiredRole);

  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();
    if (!auth.isLoggedIn) return const RouteSettings(name: AppRoutes.login);
    if (auth.role.value != requiredRole) {
      // Arahkan ke halaman masing-masing role
      return RouteSettings(
        name: auth.isOfficer
            ? AppRoutes.officerScanner
            : AppRoutes.customerHome,
      );
    }
    return null;
  }
}

// Registrasi seluruh route + binding controller per modul
abstract class AppPages {
  static final pages = <GetPage>[
    GetPage(name: AppRoutes.splash, page: () => const SplashView()),
    GetPage(name: AppRoutes.login, page: () => const LoginView()),
    // Pertemuan 2: + customerHome, + order
    // Pertemuan 3: + myTickets
    // Pertemuan 4: + officerScanner
  ];
}
