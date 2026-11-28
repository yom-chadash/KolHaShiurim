import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kol_hashiurim/core/database/database.dart';
import 'package:kol_hashiurim/models/app_user.dart';
import 'package:kol_hashiurim/services/device_service.dart';
import 'package:kol_hashiurim/services/file_service.dart';
import 'package:kol_hashiurim/services/log_service.dart';
import 'package:kol_hashiurim/models/device_info.dart';
import 'package:kol_hashiurim/services/authentication_service.dart';
import 'package:kol_hashiurim/services/password_service.dart';
import 'package:kol_hashiurim/services/private_paths.dart';
import 'package:kol_hashiurim/core/launch_mode.dart';
export 'package:kol_hashiurim/services/authentication_service.dart'
    show SessionAccess;

final databaseProvider = Provider<AppDatabase>((_) => AppDatabase());

final logServiceProvider = Provider<LogService>((_) => LogService());

final deviceServiceProvider = Provider<DeviceService>((ref) {
  final logService = ref.watch(logServiceProvider);
  final deviceService = DeviceService(logService);
  ref.onDispose(() => deviceService.dispose());
  return deviceService;
});

final fileServiceProvider = Provider<FileService>((ref) {
  final logService = ref.watch(logServiceProvider);
  return FileService(logService);
});

final connectedDevicesProvider = StreamProvider<List<ConnectedDeviceInfo>>((
  ref,
) {
  return ref.watch(deviceServiceProvider).watchConnectedDevices();
});

final authStateProvider =
    StateNotifierProvider<AuthStateNotifier, AppUserState>((ref) {
      return AuthStateNotifier(ref);
    });

final passwordServiceProvider = Provider<PasswordService>(
  (_) => const PasswordService(),
);
final authenticationServiceProvider = Provider<AuthenticationService>(
  (ref) => AuthenticationService(
    ref.watch(databaseProvider),
    ref.watch(deviceServiceProvider),
    ref.watch(passwordServiceProvider),
  ),
);
final sessionAccessProvider = StateProvider<SessionAccess?>((_) => null);
final securitySettingsProvider = StreamProvider<SecuritySetting>(
  (ref) => ref.watch(databaseProvider).watchSecuritySettings(),
);

class AuthStateNotifier extends StateNotifier<AppUserState> {
  final Ref _ref;
  int _epoch = 0;
  AuthenticatedUser? _session;

  // The parameter is retained for callers that used the old constructor.
  // Scanning now happens only on request and immediately before a file action.
  AuthStateNotifier(this._ref, {bool enableDevicePolling = false})
    : super(const AppUserState.loggedOut());

  AuthenticationService get _auth => _ref.read(authenticationServiceProvider);

  Future<List<DeviceLoginCandidate>> scanAuthorizedDevices() =>
      _auth.scanAuthorizedDevices();

  Future<void> loginWithDevice(
    ConnectedDeviceInfo drive, {
    String password = '',
  }) async {
    final epoch = ++_epoch;
    final session = await _auth.loginWithDevice(drive, password: password);
    if (epoch != _epoch || !mounted) return;
    _setSession(session);
  }

  Future<void> loginWithPassword(
    String loginName,
    String password,
    ConnectedDeviceInfo drive,
  ) async {
    final epoch = ++_epoch;
    final session = await _auth.loginWithPassword(loginName, password, drive);
    if (epoch != _epoch || !mounted) return;
    _setSession(session);
  }

  void _setSession(AuthenticatedUser session) {
    _ref.read(moderatorSessionProvider.notifier).state = false;
    _session = session;
    _ref.read(sessionAccessProvider.notifier).state = session.access;
    state = AppUserState.user(
      user: session.user,
      device: session.device,
      mountPath: session.mountPath,
    );
    _ref
        .read(logServiceProvider)
        .logUserActivity('User ${session.user.id} logged in.');
  }

  Future<void> validateSession() async {
    final session = _session;
    final epoch = _epoch;
    if (session == null || !state.isUser) {
      throw const AuthenticationException('יש להתחבר לפני ביצוע הפעולה.');
    }
    try {
      await _auth.validateSession(session);
      if (epoch != _epoch || !state.isUser) {
        throw const AuthenticationException('החיבור הסתיים. יש להתחבר מחדש.');
      }
    } catch (_) {
      if (epoch == _epoch) logout();
      rethrow;
    }
  }

  Future<void> loginAsAdmin([String? password]) async {
    if (password == null) {
      throw const AuthenticationException('נדרשת סיסמת מנהל.');
    }
    final epoch = ++_epoch;
    await _auth.authenticateAdministrator(password);
    if (epoch != _epoch || !mounted) return;
    _session = null;
    _ref.read(sessionAccessProvider.notifier).state = null;
    state = const AppUserState.admin();
    _ref
        .read(logServiceProvider)
        .logUserActivity('Administrator authenticated.');
  }

  Future<void> setupAdmin(String password) async {
    if (!_ref.read(adminLaunchProvider)) {
      throw const AuthenticationException(
        'הגדרה ראשונית מתבצעת ביישום הניהול.',
      );
    }
    final epoch = ++_epoch;
    await _auth.setupAdministrator(password);
    if (epoch != _epoch || !mounted) return;
    state = const AppUserState.admin();
  }

  void logout() {
    _ref.read(moderatorSessionProvider.notifier).state = false;
    _epoch++;
    _session = null;
    _ref.read(sessionAccessProvider.notifier).state = null;
    state = const AppUserState.loggedOut();
    _ref.read(logServiceProvider).logUserActivity('Session ended.');
  }
}

final allUsersProvider = StreamProvider<List<User>>((ref) {
  return ref.watch(databaseProvider).watchAllUsers();
});

final allRabbisProvider = StreamProvider<List<Rabbi>>((ref) {
  return ref.watch(databaseProvider).watchAllRabbis();
});

final allDevicesProvider = StreamProvider<List<DeviceWithUser>>((ref) {
  return ref.watch(databaseProvider).watchAllDevicesWithUser();
});

final appSettingsProvider = StreamProvider<AppSetting>((ref) {
  return ref.watch(databaseProvider).watchAppSettings();
});

final allAccountsProvider = StreamProvider<List<UserAccount>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.userAccounts).watch();
});

final privatePathsGuardProvider = Provider<PrivatePathsGuard>(
  (ref) => PrivatePathsGuard(),
);
