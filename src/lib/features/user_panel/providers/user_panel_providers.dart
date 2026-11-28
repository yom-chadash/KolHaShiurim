import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kol_hashiurim/core/database/database.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:kol_hashiurim/models/app_user.dart';
import 'package:kol_hashiurim/services/media_service.dart';
import 'package:kol_hashiurim/services/upload_service.dart';

final mediaServiceProvider = Provider<MediaService>((ref) => MediaService());
final uploadServiceProvider = Provider<UploadService>((ref) => UploadService());

final allowedRabbisProvider =
    StreamProvider.autoDispose<List<UserPermissionInfo>>((ref) {
      final authState = ref.watch(authStateProvider);
      final db = ref.watch(databaseProvider);
      final logService = ref.read(logServiceProvider);

      return authState.maybeMap(
        user: (userState) {
          logService.logInfo(
            'Watching permissions for user: ${userState.user.name}',
          );
          return db.watchPermissionsForUser(userState.user.id);
        },
        orElse: () {
          logService.logInfo(
            'No user logged in, returning empty stream for allowed rabbis.',
          );
          return Stream.value([]);
        },
      );
    });
