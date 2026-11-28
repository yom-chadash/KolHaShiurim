import 'dart:async';
import 'dart:io';
import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:kol_hashiurim/core/database/database.dart';

void main() {
  test(
    'separate uploader and administrator connections refresh only on external commits',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'kol-shared-database-',
      );
      final previousWarning =
          driftRuntimeOptions.dontWarnAboutMultipleDatabases;
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final administrator = AppDatabase.forDirectory(
        directory,
        externalChangeInterval: const Duration(milliseconds: 25),
      );
      final uploader = AppDatabase.forDirectory(
        directory,
        externalChangeInterval: const Duration(milliseconds: 25),
      );
      StreamSubscription<List<PendingUpload>>? requestsSubscription;
      StreamSubscription<SecuritySetting>? settingsSubscription;
      try {
        await administrator.getSecuritySettings();
        await uploader.getSecuritySettings();
        var requestEmissions = 0;
        final initialRequests = Completer<void>();
        final receivedRequest = Completer<void>();
        requestsSubscription = administrator
            .select(administrator.pendingUploads)
            .watch()
            .listen((requests) {
              requestEmissions++;
              if (!initialRequests.isCompleted) initialRequests.complete();
              if (requests.any((request) => request.fileName == 'lesson.wav') &&
                  !receivedRequest.isCompleted) {
                receivedRequest.complete();
              }
            });
        await initialRequests.future.timeout(const Duration(seconds: 5));
        await uploader
            .into(uploader.pendingUploads)
            .insert(
              PendingUploadsCompanion.insert(
                stagingPath: '/private/example.wav',
                destinationDirectory: '/public',
                fileName: 'lesson.wav',
                submittedAt: DateTime.now(),
              ),
            );
        await receivedRequest.future.timeout(const Duration(seconds: 5));
        final afterExternalCommit = requestEmissions;
        await Future<void>.delayed(const Duration(milliseconds: 150));
        expect(
          requestEmissions,
          afterExternalCommit,
          reason: 'unchanged data_version must not endlessly rebuild streams',
        );

        final settingReceived = Completer<void>();
        settingsSubscription = uploader.watchSecuritySettings().listen((
          settings,
        ) {
          if (settings.allowDocuments && !settingReceived.isCompleted) {
            settingReceived.complete();
          }
        });
        await administrator.updateSecuritySettings(
          const SecuritySettingsCompanion(allowDocuments: Value(true)),
        );
        await settingReceived.future.timeout(const Duration(seconds: 5));
        expect((await uploader.getSecuritySettings()).allowDocuments, isTrue);
        final timeout = await administrator
            .customSelect('PRAGMA busy_timeout')
            .getSingle();
        expect(timeout.data.values.single, 5000);
      } finally {
        await requestsSubscription?.cancel();
        await settingsSubscription?.cancel();
        await administrator.close();
        await uploader.close();
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = previousWarning;
        await directory.delete(recursive: true);
      }
    },
  );
}
