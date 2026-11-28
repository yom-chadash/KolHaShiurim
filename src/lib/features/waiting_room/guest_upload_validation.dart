import 'package:path/path.dart' as p;

import '../../core/database/database.dart';
import '../../models/device_info.dart';
import '../../services/authentication_service.dart';
import '../../services/device_service.dart';
import '../../services/private_paths.dart';

/// Capture the selected physical drive, not a widget ref or a mutable selection.
Future<void> Function() captureGuestDeviceValidation(
  DeviceService devices,
  ConnectedDeviceInfo selected,
) {
  final serial = AuthenticationService.normalizeSerial(selected.serialNumber);
  final mount = p.normalize(selected.mountPath);
  return () async {
    final connected = await devices.getConnectedDevices();
    if (!connected.any(
      (drive) =>
          AuthenticationService.normalizeSerial(drive.serialNumber) == serial &&
          p.equals(p.normalize(drive.mountPath), mount),
    )) {
      throw StateError('ההתקן הוסר או הוחלף. יש לסרוק ולבחור קובץ מחדש.');
    }
  };
}

Future<void> Function() captureGuestDestinationValidation({
  required AppDatabase database,
  required PrivatePathsGuard privatePaths,
  required String rootPath,
}) => () async {
  final settings = await database.getSecuritySettings();
  final currentRoot = settings.waitingRoomRootPath;
  if (!settings.waitingRoomEnabled ||
      currentRoot == null ||
      !p.equals(p.normalize(rootPath), p.normalize(currentRoot))) {
    throw StateError('הגדרות חדר ההמתנה השתנו. יש להתחיל מחדש.');
  }
  await privatePaths.ensurePublicDirectory(rootPath);
};
