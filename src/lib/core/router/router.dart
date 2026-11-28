import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:kol_hashiurim/core/launch_mode.dart';
import 'package:kol_hashiurim/features/auth/login_screen.dart';
import 'package:kol_hashiurim/features/auth/admin_login_screen.dart';
import 'package:kol_hashiurim/features/admin_panel/screens/admin_panel_screen.dart';
import 'package:kol_hashiurim/features/user_panel/screens/user_transfer_screen.dart';
import 'package:kol_hashiurim/features/waiting_room/guest_upload_screen.dart';
import 'package:kol_hashiurim/features/waiting_room/moderation_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refreshListenable = ValueNotifier<int>(0);
  ref.onDispose(refreshListenable.dispose);

  ref.listen(authStateProvider, (_, __) => refreshListenable.value++);
  ref.listen(moderatorSessionProvider, (_, __) => refreshListenable.value++);

  return GoRouter(
    initialLocation: ref.read(adminLaunchProvider) ? '/admin-login' : '/login',
    refreshListenable: refreshListenable,
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/admin-login',
        builder: (context, state) => const AdminLoginScreen(),
      ),
      GoRoute(
        path: '/guest',
        builder: (context, state) => const GuestUploadScreen(),
      ),
      GoRoute(
        path: '/moderator-login',
        builder: (context, state) => const ModeratorLoginScreen(),
      ),
      GoRoute(
        path: '/moderation',
        builder: (context, state) => const ModerationScreen(),
      ),
      GoRoute(
        path: '/user',
        builder: (context, state) => const UserTransferScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminPanelScreen(),
      ),
    ],
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      final currentLocation = state.uri.path;

      if (authState.isAdmin &&
          currentLocation != '/admin' &&
          currentLocation != '/moderation') {
        return '/admin';
      }

      if (authState.isUser && currentLocation != '/user') {
        return '/user';
      }

      if (!authState.isAdmin && currentLocation == '/admin') {
        return '/admin-login';
      }

      if (!authState.isUser && currentLocation == '/user') return '/login';

      if (currentLocation == '/moderation' &&
          !authState.isAdmin &&
          !ref.read(moderatorSessionProvider)) {
        return '/moderator-login';
      }

      return null;
    },
  );
});
