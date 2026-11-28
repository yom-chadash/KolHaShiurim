import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/database/database.dart';
import '../../core/launch_mode.dart';
import '../../core/providers/providers.dart';
import '../../services/pending_upload_service.dart';

final pendingStagingDirectoryProvider = FutureProvider<Directory>(
  (ref) async => Directory(
    p.join((await getApplicationSupportDirectory()).path, 'pending_uploads'),
  ),
);

final pendingUploadServiceProvider = FutureProvider<PendingUploadService>((
  ref,
) async {
  final database = ref.watch(databaseProvider);
  final directory = await ref.watch(pendingStagingDirectoryProvider.future);
  return PendingUploadService(
    database: database,
    stagingDirectory: directory,
    mayModerate: () =>
        ref.read(authStateProvider).isAdmin ||
        ref.read(moderatorSessionProvider),
  );
});

final pendingUploadsProvider = StreamProvider.autoDispose<List<PendingUpload>>((
  ref,
) async* {
  final authorized =
      ref.watch(authStateProvider).isAdmin ||
      ref.watch(moderatorSessionProvider);
  if (!authorized) {
    yield [];
    return;
  }
  final service = await ref.watch(pendingUploadServiceProvider.future);
  yield* service.watchPending();
});
