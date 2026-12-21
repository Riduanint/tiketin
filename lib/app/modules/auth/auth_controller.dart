import 'package:get/get.dart';

import '../../core/storage/secure_storage.dart';
import '../../data/models/user_model.dart';
import '../../data/providers/api_provider.dart';
import '../../routes/app_routes.dart';

// Controller sesi global: login, logout, dan auto-routing berdasarkan role
class AuthController extends GetxController {
  final SessionStorage storage;
  final ApiProvider api;

  AuthController({SessionStorage? storage, ApiProvider? api})
    : storage = storage ?? SecureStorage(),
      api = api ?? ApiProvider();

  final isInitialized = false.obs;
  final isLoading = false.obs;

  final RxnString token = RxnString();
  final RxnString role = RxnString();
  final RxnString userName = RxnString();

  bool get isLoggedIn => token.value != null && token.value!.isNotEmpty;
  bool get isOfficer => role.value == 'officer';
  bool get isCustomer => role.value == 'customer';

  @override
  void onInit() {
    super.onInit();
    _loadSession();
  }

  Future<void> _loadSession() async {
    token.value = await storage.token;
    role.value = await storage.role;
    userName.value = await storage.userName;
    isInitialized.value = true;
  }

  // FR-01.1: login email+password; FR-01.3: arahkan sesuai role
  Future<bool> login(String email, String password) async {
    isLoading.value = true;
    try {
      final result = await api.login(email, password);
      await storage.saveSession(
        token: result.token,
        role: result.user.role,
        name: result.user.name,
        email: result.user.email,
      );
      token.value = result.token;
      role.value = result.user.role;
      userName.value = result.user.name;
      routeAfterLogin(result.user);
      return true;
    } catch (_) {
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await api.logout(); // revoke token di server (best-effort)
    } catch (_) {}
    await storage.clear();
    token.value = null;
    role.value = null;
    userName.value = null;
    goToLogin();
  }

  // Titik navigasi — di-override pada unit test (tanpa GetMaterialApp)
  void routeAfterLogin(UserModel user) {
    Get.offAllNamed(
      user.isOfficer ? AppRoutes.officerScanner : AppRoutes.customerHome,
    );
  }

  void goToLogin() => Get.offAllNamed(AppRoutes.login);
}
