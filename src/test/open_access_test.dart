import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kol_hashiurim/core/database/database.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:kol_hashiurim/core/router/router.dart';
import 'package:kol_hashiurim/features/auth/login_screen.dart';
import 'package:kol_hashiurim/features/auth/admin_login_screen.dart';
import 'package:kol_hashiurim/services/device_service.dart';

import 'helpers/test_log_service.dart';

void main() {
  testWidgets('public entry guards administration and transfer routes', (
    tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final logger = TestLogService();
    final devices = DeviceService(logger, scanDevices: () async => []);
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        securitySettingsProvider.overrideWith(
          (ref) => Stream.value(
            const SecuritySetting(
              id: 1,
              waitingRoomEnabled: false,
              allowDocuments: false,
            ),
          ),
        ),
        logServiceProvider.overrideWithValue(logger),
        deviceServiceProvider.overrideWithValue(devices),
        authStateProvider.overrideWith(
          (ref) => AuthStateNotifier(ref, enableDevicePolling: false),
        ),
      ],
    );
    final router = container.read(routerProvider);
    addTearDown(() async {
      router.dispose();
      container.dispose();
      devices.dispose();
      await database.close();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    // Let asset and filesystem futures finish before checking the initial route.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/login');
    expect(find.byType(LoginScreen), findsOneWidget);

    router.go('/admin');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/admin-login');
    expect(find.byType(AdminLoginScreen), findsOneWidget);
    expect(find.text('הגדרה וכניסה לניהול'), findsNothing);

    // Device authorization still controls access to the transfer panel.
    router.go('/user');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');

    router.go('/moderation');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/moderator-login');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
