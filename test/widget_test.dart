import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smartpass_mobile/app/core/storage/secure_storage.dart';
import 'package:smartpass_mobile/app/data/models/user_model.dart';
import 'package:smartpass_mobile/app/data/providers/api_provider.dart';
import 'package:smartpass_mobile/app/modules/auth/auth_controller.dart';
import 'package:smartpass_mobile/app/modules/auth/login_view.dart';
import 'package:smartpass_mobile/app/routes/app_routes.dart';

class _FakeSessionStorage implements SessionStorage {
  String? _token;
  String? _role;
  String? _name;

  @override
  Future<void> saveSession({
    required String token,
    required String role,
    required String name,
    required String email,
  }) async {
    _token = token;
    _role = role;
    _name = name;
  }

  @override
  Future<String?> get token async => _token;

  @override
  Future<String?> get role async => _role;

  @override
  Future<String?> get userName async => _name;

  @override
  Future<void> clear() async {
    _token = null;
    _role = null;
    _name = null;
  }
}

class _FakeApiProvider extends ApiProvider {
  bool shouldFailLogin = false;
  String roleToReturn = 'customer';
  bool logoutCalled = false;

  @override
  Future<LoginResult> login(String email, String password) async {
    if (shouldFailLogin) {
      throw Exception('Unauthorized');
    }
    return LoginResult(
      token: 'fake-token-123',
      user: UserModel(
        id: 2,
        name: 'Test User',
        email: email,
        role: roleToReturn,
      ),
    );
  }

  @override
  Future<void> logout() async {
    logoutCalled = true;
  }
}

class _TestableAuthController extends AuthController {
  String? lastRoute;

  _TestableAuthController({required super.storage, required super.api});

  @override
  void routeAfterLogin(UserModel user) {
    lastRoute = user.isOfficer
        ? AppRoutes.officerScanner
        : AppRoutes.customerHome;
  }

  @override
  void goToLogin() {
    lastRoute = AppRoutes.login;
  }
}

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  test('AuthController login saves session and routes customer', () async {
    final storage = _FakeSessionStorage();
    final api = _FakeApiProvider();
    final controller = _TestableAuthController(storage: storage, api: api);
    controller.onInit();

    final ok = await controller.login('customer@smartpass.id', 'password123');

    expect(ok, isTrue);
    expect(controller.isLoggedIn, isTrue);
    expect(controller.isCustomer, isTrue);
    expect(await storage.token, 'fake-token-123');
    expect(controller.lastRoute, AppRoutes.customerHome);
  });

  test('AuthController routes officer to scanner and clears on logout', () async {
    final storage = _FakeSessionStorage();
    final api = _FakeApiProvider()..roleToReturn = 'officer';
    final controller = _TestableAuthController(storage: storage, api: api);
    controller.onInit();

    final ok = await controller.login('officer@smartpass.id', 'password123');
    expect(ok, isTrue);
    expect(controller.isOfficer, isTrue);
    expect(controller.lastRoute, AppRoutes.officerScanner);

    await controller.logout();
    expect(api.logoutCalled, isTrue);
    expect(controller.isLoggedIn, isFalse);
    expect(await storage.token, isNull);
    expect(controller.lastRoute, AppRoutes.login);
  });

  testWidgets('LoginView validates empty fields and renders demo info', (
    WidgetTester tester,
  ) async {
    final storage = _FakeSessionStorage();
    final api = _FakeApiProvider();
    Get.put<AuthController>(
      _TestableAuthController(storage: storage, api: api),
    );

    await tester.pumpWidget(const GetMaterialApp(home: LoginView()));

    expect(find.text('SmartPass'), findsOneWidget);
    expect(find.byKey(const Key('emailField')), findsOneWidget);
    expect(find.byKey(const Key('passwordField')), findsOneWidget);

    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
  });
}
