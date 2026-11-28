import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:tray_manager/tray_manager.dart';

import 'window_actions.dart';

class TrayInitializer with TrayListener {
  final ProviderContainer _container;
  TrayInitializer(this._container);

  Future<void> init() async {
    trayManager.addListener(this);

    await trayManager.setIcon('assets/icons/app_icon.ico');
    await trayManager.setToolTip('קול השיעורים');

    final menu = Menu(
      items: [
        MenuItem(
          label: 'פתח קול השיעורים',
          onClick: (_) => WindowActions.showCurrentPanel(),
        ),
        MenuItem(
          label: 'כניסה לניהול',
          onClick: (_) {
            _container.read(authStateProvider.notifier).logout();
            WindowActions.showAdminPanel();
          },
        ),
        MenuItem.separator(),
        MenuItem(label: 'יציאה', onClick: (_) => WindowActions.exitApp()),
      ],
    );
    await trayManager.setContextMenu(menu);
  }

  @override
  void onTrayIconMouseDown() {
    WindowActions.showCurrentPanel();
  }

  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }
}
