import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_hebrew_date_picker/material_hebrew_date_picker.dart';
import 'package:path/path.dart' as p;
import 'package:kol_hashiurim/core/database/database.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:kol_hashiurim/features/user_panel/providers/user_panel_providers.dart';
import 'package:kol_hashiurim/features/user_panel/utils/upload_metadata.dart';
import 'package:kol_hashiurim/features/user_panel/utils/upload_authorization.dart';
import 'package:kol_hashiurim/features/user_panel/widgets/audio_preview_panel.dart';
import 'package:kol_hashiurim/features/user_panel/widgets/managed_folder_dialog.dart';
import 'package:kol_hashiurim/features/user_panel/widgets/scoped_file_browser.dart';
import 'package:kol_hashiurim/models/app_user.dart';
import 'package:kol_hashiurim/services/scoped_file_system.dart';
import 'package:kol_hashiurim/services/upload_service.dart';
import 'package:kol_hashiurim/tray/window_actions.dart';

class UserTransferScreen extends ConsumerWidget {
  const UserTransferScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(authStateProvider)
        .maybeWhen(
          user: (user, device, mountPath) => _UploadWizard(
            key: ValueKey('${user.id}:${device.serialNumber}:$mountPath'),
            user: user,
            device: device,
            mountPath: mountPath,
          ),
          orElse: () => const Scaffold(
            body: Center(child: Text('יש להתחבר כדי להעלות שיעורים')),
          ),
        );
  }
}

class _Destination {
  final UserPermissionInfo permission;
  final String? specificPath;
  _Destination(this.permission, this.specificPath);
  String get key =>
      '${permission.rabbi.id}:${AppDatabase.normalizePermissionPath(specificPath)}';
  String get path => specificPath == null || specificPath!.isEmpty
      ? permission.rabbi.targetPath
      : p.join(permission.rabbi.targetPath, specificPath!);
  String get label =>
      '${permission.rabbi.name}${specificPath == null || specificPath!.isEmpty ? '' : ' / $specificPath'}';
}

enum _UploadAction { keepSource, deleteSource, logout }

class _UploadWizard extends ConsumerStatefulWidget {
  final User user;
  final Device device;
  final String mountPath;
  const _UploadWizard({
    super.key,
    required this.user,
    required this.device,
    required this.mountPath,
  });

  @override
  ConsumerState<_UploadWizard> createState() => _UploadWizardState();
}

class _UploadWizardState extends ConsumerState<_UploadWizard> {
  final _name = TextEditingController();
  final _removeStart = TextEditingController();
  final _removeEnd = TextEditingController();
  final _nameFocus = FocusNode();
  final _previewKey = GlobalKey<AudioPreviewPanelState>();
  ScopedFileSystem? _sourceScope;
  String? _initialDirectory;
  File? _selected;
  String? _destinationKey;
  String? _destinationPath;
  String? _error;
  String? _notice;
  int _step = 0;
  int _refresh = 0;
  bool _busy = false;
  bool _keyboard = false;
  bool _inIsrael = true;
  DateTime _date = DateTime.now();
  AppSetting? _settings;
  _UploadAction _action = _UploadAction.keepSource;
  UploadTransaction? _pending;
  Timer? _countdown;
  bool _logoutAfterCommit = false;
  late final Future<bool> Function() _windowCloseGuard;

  bool get _audio =>
      _selected != null &&
      ScopedFileSystem.audioExtensions.contains(
        p.extension(_selected!.path).toLowerCase(),
      );

  @override
  void initState() {
    super.initState();
    _windowCloseGuard = _finishBeforeClose;
    WindowActions.beforeWindowClose = _windowCloseGuard;
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    try {
      final database = ref.read(databaseProvider);
      final settings = await database.getAppSettings();
      final security = await database.getSecuritySettings();
      final restrict = ref.read(sessionAccessProvider)?.restrictSource ?? true;
      final mountScope = ScopedFileSystem(
        rootPath: widget.mountPath,
        allowDocuments: security.allowDocuments,
      );
      final preferred = widget.device.sourcePath.isEmpty
          ? widget.mountPath
          : p.join(widget.mountPath, widget.device.sourcePath);
      String initial;
      try {
        initial = await mountScope.resolvePath(preferred);
      } catch (_) {
        if (restrict) rethrow;
        initial = await mountScope.resolvePath(widget.mountPath);
      }
      if (!mounted) return;
      setState(() {
        _settings = settings;
        _sourceScope = ScopedFileSystem(
          rootPath: restrict ? initial : widget.mountPath,
          allowDocuments: security.allowDocuments,
        );
        _initialDirectory = initial;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'לא ניתן לפתוח את התקן המקור: $error');
      }
    }
  }

  @override
  void dispose() {
    _countdown?.cancel();
    if (identical(WindowActions.beforeWindowClose, _windowCloseGuard)) {
      WindowActions.beforeWindowClose = null;
    }
    // Leaving the screen also closes the correction window. The receipt
    // independently validates any deferred source deletion.
    final pending = _pending;
    if (pending != null) unawaited(pending.commit().catchError((Object _) {}));
    _name.dispose();
    _removeStart.dispose();
    _removeEnd.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  List<_Destination> _destinations(List<UserPermissionInfo> permissions) => [
    for (final permission in permissions)
      for (final path
          in permission.specificPaths.isEmpty
              ? <String?>[null]
              : permission.specificPaths)
        _Destination(permission, path),
  ];

  _Destination? _selectedDestination(List<UserPermissionInfo> permissions) {
    for (final destination in _destinations(permissions)) {
      if (destination.key == _destinationKey) return destination;
    }
    return null;
  }

  Future<_Destination> _authorizeDestination({
    bool requireManage = false,
  }) async {
    await ref.read(authStateProvider.notifier).validateSession();
    final permissions = await ref
        .read(databaseProvider)
        .watchPermissionsForUser(widget.user.id)
        .first;
    final destination = _selectedDestination(permissions);
    if (destination == null) {
      throw StateError('הרשאת היעד השתנתה. יש לבחור יעד מורשה מחדש.');
    }
    if (_destinationPath == null ||
        !p.equals(_destinationPath!, destination.path)) {
      throw StateError('תיקיית היעד שונתה. יש לבחור אותה מחדש.');
    }
    if (requireManage &&
        !destination.permission.canManagePath(destination.specificPath)) {
      throw StateError('ההרשאה לתיקייה זו מאפשרת העלאה בלבד.');
    }
    final baseScope = ScopedFileSystem(
      rootPath: destination.permission.rabbi.targetPath,
      allowDocuments: true,
    );
    await ref
        .read(privatePathsGuardProvider)
        .ensurePublicDirectory(destination.permission.rabbi.targetPath);
    await baseScope.resolvePath(destination.path);
    return destination;
  }

  void _select(File file) {
    if (_selected?.path == file.path) return;
    setState(() {
      _selected = file;
      _name.text = p.basenameWithoutExtension(file.path);
      _removeStart.clear();
      _removeEnd.clear();
      _date = DateTime.now();
      _action = _UploadAction.keepSource;
      _error = null;
      _notice = null;
    });
  }

  String _fileName({File? preparedSource}) {
    final base = _name.text.trim();
    if (base.isEmpty ||
        base == '.' ||
        base == '..' ||
        RegExp(r'[\\/:*?"<>|\u0000-\u001F]').hasMatch(base) ||
        base.endsWith('.') ||
        base.length > 180) {
      throw const FormatException(
        'יש להזין שם קובץ תקין ללא לוכסנים או התווים : * ? " < > |',
      );
    }
    final extension = _settings?.convertToMp3 == true && _audio
        ? '.mp3'
        : p.extension((preparedSource ?? _selected)!.path);
    return '$base$extension';
  }

  Future<void> _next() async {
    if (_busy || _pending != null) return;
    setState(() => _error = null);
    if (_step == 0) {
      if (_selected == null) {
        setState(() => _error = 'יש לבחור קובץ מההתקן');
        return;
      }
      try {
        await _sourceScope!.file(_selected!.path);
        await _previewKey.currentState?.stop();
        if (mounted) setState(() => _step = 1);
      } catch (error) {
        if (mounted) setState(() => _error = '$error');
      }
    } else if (_step == 1) {
      try {
        if (_destinationKey == null) throw StateError('יש לבחור תיקיית יעד');
        _fileName();
        if (_audio) {
          parseTrimDuration(_removeStart.text);
          parseTrimDuration(_removeEnd.text);
        }
        await _authorizeDestination();
        if (mounted) setState(() => _step = 2);
      } catch (error) {
        if (mounted) setState(() => _error = '$error');
      }
    } else {
      await _publish();
    }
  }

  Future<void> _publish() async {
    if (_busy || _pending != null) return;
    final source = _selected;
    if (source == null || _sourceScope == null || _settings == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final destination = await _authorizeDestination();
      final database = ref.read(databaseProvider);
      final logger = ref.read(logServiceProvider);
      final userId = widget.user.id;
      final authorize = captureUploadAuthorization(
        privatePaths: ref.read(privatePathsGuardProvider),
        auth: ref.read(authStateProvider.notifier),
        database: database,
        userId: userId,
        rabbiId: destination.permission.rabbi.id,
        specificPath: destination.specificPath,
        destinationPath: destination.path,
        requireDocuments: !_audio,
      );
      final security = await database.getSecuritySettings();
      if (!mounted) return;
      final sourceScope = ScopedFileSystem(
        rootPath: _sourceScope!.rootPath,
        allowDocuments: security.allowDocuments,
      );
      await sourceScope.file(source.path);
      await _previewKey.currentState?.stop();
      var prepared = source;
      if (_audio) {
        final start = parseTrimDuration(_removeStart.text);
        final end = parseTrimDuration(_removeEnd.text);
        if (start > Duration.zero || end > Duration.zero) {
          prepared = await ref
              .read(mediaServiceProvider)
              .trimCopy(
                source: source,
                sourceScope: sourceScope,
                removeStart: start,
                removeEnd: end,
              );
        }
      }
      // Long media processing must not outlive the account/device permission.
      await authorize();
      if (!mounted) return;
      final receipt = await ref
          .read(uploadServiceProvider)
          .publish(
            source: prepared,
            sourceScope: sourceScope,
            destinationScope: ScopedFileSystem(
              rootPath: destination.path,
              allowDocuments: security.allowDocuments,
            ),
            destinationDirectory: destination.path,
            fileName: _fileName(preparedSource: prepared),
            originalSource: source,
            deleteSourceOnCommit: _action == _UploadAction.deleteSource,
            convertToMp3: _settings!.convertToMp3 && _audio,
            mp3Bitrate: _settings!.mp3Bitrate,
            authorize: authorize,
          );
      if (!mounted) {
        await receipt.commit();
        return;
      }
      _logoutAfterCommit = _action == _UploadAction.logout;
      setState(() {
        _pending = receipt;
        _busy = false;
      });
      _countdown = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted && _pending == receipt) setState(() {});
      });
      unawaited(() async {
        Object? completionError;
        try {
          await receipt.completion;
        } catch (error) {
          completionError = error;
        }
        if (receipt.isCommitted) {
          try {
            await database.logTransfer(
              TransfersCompanion.insert(
                userId: userId,
                sourceFile: source.path,
                destinationFile: receipt.destination.path,
                timestamp: DateTime.now(),
              ),
            );
          } catch (error, stack) {
            await logger.logError(
              'Publication completed but transfer log failed',
              error,
              stack,
            );
          }
        }
        if (!mounted || _pending != receipt) return;
        _countdown?.cancel();
        if (receipt.wasUndone) {
          setState(() {
            _pending = null;
            _busy = false;
            _step = 1;
            _notice = 'ההעלאה בוטלה. אפשר לתקן ולשלוח שוב.';
          });
        } else {
          final logout = _logoutAfterCommit;
          setState(() {
            _pending = null;
            _busy = false;
            _step = 0;
            _selected = null;
            _refresh++;
            _notice = completionError == null
                ? 'השיעור הועלה בהצלחה. אפשר לבחור קובץ נוסף.'
                : receipt.isCommitted
                ? 'השיעור הועלה, אך קובץ המקור נשאר בהתקן: $completionError'
                : 'לא ניתן להשלים את הפעולה: $completionError';
          });
          if (logout && completionError == null) {
            ref.read(authStateProvider.notifier).logout();
          }
        }
      }());
    } catch (error, stack) {
      if (mounted) {
        ref.read(logServiceProvider).logError('Upload failed', error, stack);
        setState(() {
          _error = '$error';
          _busy = false;
        });
      }
    }
  }

  Future<void> _undo() async {
    final pending = _pending;
    if (pending == null) return;
    setState(() => _busy = true);
    try {
      await pending.undo();
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = '$error';
          _busy = false;
        });
      }
    }
  }

  Future<void> _closeCorrection() async {
    final pending = _pending;
    if (pending == null) return;
    setState(() => _busy = true);
    try {
      await pending.commit();
    } catch (_) {
      /* receipt.completion reports the exact committed/error state. */
    }
  }

  Future<void> _logout() async {
    if (!await _stopPreview()) return;
    final pending = _pending;
    if (pending != null) {
      try {
        await pending.commit();
      } catch (error) {
        if (mounted) {
          setState(
            () => _error = 'ההעלאה נשמרה אך מחיקת המקור לא הושלמה: $error',
          );
        }
        return;
      }
    }
    if (mounted) ref.read(authStateProvider.notifier).logout();
  }

  Future<bool> _finishBeforeClose() async {
    if (_busy) {
      if (mounted) {
        setState(() => _error = 'יש להמתין לסיום הפעולה לפני סגירת החלון.');
      }
      return false;
    }
    try {
      await _previewKey.currentState?.stop();
      await _pending?.commit();
      return true;
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = 'ההעלאה נשמרה אך ניקוי קובץ המקור לא הושלם: $error',
        );
      }
      return false;
    }
  }

  Future<void> _reset() async {
    if (!await _stopPreview()) return;
    if (!mounted) return;
    setState(() {
      _selected = null;
      _step = 0;
      _name.clear();
      _removeStart.clear();
      _removeEnd.clear();
      _error = null;
    });
  }

  Future<bool> _stopPreview() async {
    try {
      await _previewKey.currentState?.stop();
      return true;
    } catch (error) {
      if (mounted) setState(() => _error = 'לא ניתן לעצור את ההשמעה: $error');
      return false;
    }
  }

  Future<void> _chooseDate() async {
    final date = await showMaterialHebrewDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
      hebrewFormat: true,
    );
    if (date != null && mounted) setState(() => _date = date);
  }

  void _insert(String token) {
    insertAtSelection(_name, token);
    _nameFocus.requestFocus();
    setState(() {});
  }

  Future<void> _insertNumber() async {
    try {
      final destination = await _authorizeDestination();
      final entries = await ScopedFileSystem(
        rootPath: destination.path,
        allowDocuments: true,
      ).list(destination.path);
      if (mounted) _insert('${nextLectureNumber(entries)}');
    } catch (error) {
      if (mounted) setState(() => _error = 'לא ניתן לחשב מספר שיעור: $error');
    }
  }

  Future<void> _manage() async {
    try {
      final destination = await _authorizeDestination(requireManage: true);
      if (!mounted || _sourceScope == null) return;
      final authorize = captureUploadAuthorization(
        privatePaths: ref.read(privatePathsGuardProvider),
        auth: ref.read(authStateProvider.notifier),
        database: ref.read(databaseProvider),
        userId: widget.user.id,
        rabbiId: destination.permission.rabbi.id,
        specificPath: destination.specificPath,
        destinationPath: destination.path,
        requireManage: true,
      );
      await showDialog<void>(
        context: context,
        builder: (context) => ManagedFolderDialog(
          scope: ScopedFileSystem(
            rootPath: destination.path,
            allowDocuments: true,
          ),
          deviceScope: ScopedFileSystem(
            rootPath: widget.mountPath,
            allowDocuments: true,
          ),
          title: destination.label,
          relativeExportFolder: p.join(
            p.basename(destination.permission.rabbi.targetPath),
            destination.specificPath ?? '',
          ),
          authorize: authorize,
        ),
      );
      if (mounted) setState(() => _refresh++);
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissions = ref.watch(allowedRabbisProvider);
    final access = ref.watch(sessionAccessProvider);
    final destinations = _destinations(permissions.value ?? []);
    final destination = _selectedDestination(permissions.value ?? []);
    final pending = _pending;
    final blocked = _busy || pending != null;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || blocked) return;
        if (_step > 0) {
          setState(() => _step--);
        } else {
          unawaited(_logout());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('העלאת שיעור — שלום, ${widget.user.name}'),
          actions: [
            TextButton.icon(
              onPressed: _busy ? null : _logout,
              icon: const Icon(Icons.logout),
              label: const Text('התנתק'),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (var i = 0; i < 3; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: OutlinedButton.icon(
                          style: i == _step
                              ? OutlinedButton.styleFrom(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.primaryContainer,
                                  disabledForegroundColor: Theme.of(
                                    context,
                                  ).colorScheme.onPrimaryContainer,
                                  disabledBackgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.primaryContainer,
                                )
                              : null,
                          onPressed: !blocked && i < _step
                              ? () => setState(() => _step = i)
                              : null,
                          icon: CircleAvatar(
                            radius: 12,
                            backgroundColor: i == _step
                                ? Theme.of(context).colorScheme.primary
                                : null,
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          label: Text(
                            const ['בחירת קובץ', 'שם והכנה', 'סיכום והעלאה'][i],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (_error != null) _message(_error!, error: true),
              if (_notice != null && pending == null) _message(_notice!),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: LinearProgressIndicator(),
                ),
              if (pending != null) _correctionCard(pending),
              Expanded(
                child: AbsorbPointer(
                  absorbing: blocked,
                  child: switch (_step) {
                    0 =>
                      _sourceScope == null || _initialDirectory == null
                          ? Center(
                              child: _error == null
                                  ? const CircularProgressIndicator()
                                  : FilledButton(
                                      onPressed: () {
                                        setState(() => _error = null);
                                        unawaited(_initialize());
                                      },
                                      child: const Text('נסה שוב'),
                                    ),
                            )
                          : Column(
                              children: [
                                Expanded(
                                  child: ScopedFileBrowser(
                                    scope: _sourceScope!,
                                    initialDirectory: _initialDirectory!,
                                    selectedFile: _selected,
                                    onSelected: _select,
                                    refreshToken: _refresh,
                                    authorize: ref
                                        .read(authStateProvider.notifier)
                                        .validateSession,
                                  ),
                                ),
                                if (_audio)
                                  AudioPreviewPanel(
                                    key: _previewKey,
                                    file: _selected,
                                    authorize: ref
                                        .read(authStateProvider.notifier)
                                        .validateSession,
                                  ),
                              ],
                            ),
                    1 => _details(destinations, destination, access),
                    _ => _summary(destination, access),
                  },
                ),
              ),
              if (permissions.hasError)
                _message(
                  'לא ניתן לטעון הרשאות: ${permissions.error}',
                  error: true,
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: blocked
                        ? null
                        : () {
                            if (_step == 0) {
                              unawaited(_logout());
                            } else {
                              setState(() => _step--);
                            }
                          },
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('חזור'),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: blocked ? null : _reset,
                    child: const Text('בטל שינויים'),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    key: const ValueKey('wizard-next'),
                    onPressed: blocked || _sourceScope == null ? null : _next,
                    icon: Icon(
                      _step == 2 ? Icons.upload_file : Icons.arrow_forward,
                    ),
                    label: Text(_step == 2 ? 'העלה את השיעור' : 'הבא'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _message(String text, {bool error = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      text,
      style: TextStyle(
        color: error ? Theme.of(context).colorScheme.error : null,
      ),
    ),
  );

  Widget _correctionCard(UploadTransaction receipt) {
    final seconds = receipt.deadline
        .difference(DateTime.now())
        .inSeconds
        .clamp(0, 20);
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: ListTile(
        leading: const Icon(Icons.check_circle_outline),
        title: Text('השיעור הועלה: ${p.basename(receipt.destination.path)}'),
        subtitle: Text(
          'אפשר לבטל ולחזור לעריכה במשך $seconds שניות.${_logoutAfterCommit ? ' לאחר מכן החשבון יתנתק.' : ''}${_action == _UploadAction.deleteSource ? ' קובץ המקור יימחק רק בסיום חלון זה.' : ''}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: _busy || !receipt.canUndo ? null : _undo,
              child: const Text('בטל וערוך'),
            ),
            IconButton(
              tooltip: 'סיים וסגור אפשרות עריכה',
              onPressed: _busy ? null : _closeCorrection,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }

  Widget _details(
    List<_Destination> destinations,
    _Destination? selected,
    SessionAccess? access,
  ) {
    final tokens = UploadDateTokens.forDate(_date, inIsrael: _inIsrael);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'קובץ מקור: ${_selected == null ? '' : p.basename(_selected!.path)}',
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            key: ValueKey(
              'destinations:${destinations.map((d) => d.key).join('|')}',
            ),
            initialValue: selected?.key,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'תיקיית יעד מורשית',
              border: OutlineInputBorder(),
            ),
            items: destinations
                .map(
                  (destination) => DropdownMenuItem(
                    value: destination.key,
                    child: Text(destination.label),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() {
              _destinationKey = value;
              _destinationPath = destinations
                  .where((d) => d.key == value)
                  .firstOrNull
                  ?.path;
            }),
          ),
          if (destinations.isEmpty)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('אין תיקיות יעד מורשות. יש לפנות לאחראי העמדה.'),
            ),
          if (selected != null &&
              selected.permission.canManagePath(selected.specificPath))
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _manage,
                icon: const Icon(Icons.folder_shared_outlined),
                label: const Text('ניהול התיקייה והעתקה להתקן'),
              ),
            ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('upload-name'),
            controller: _name,
            focusNode: _nameFocus,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'שם השיעור',
              border: const OutlineInputBorder(),
              helperText:
                  'השם נשמר כפי שתכתבו; שם הרב אינו נוסף אוטומטית. הסיומת תתווסף בנפרד.',
              helperMaxLines: 2,
              suffixIcon: IconButton(
                tooltip: 'מקלדת על המסך',
                onPressed: () => setState(() => _keyboard = !_keyboard),
                icon: const Icon(Icons.keyboard_outlined),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: _chooseDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  'תאריך: ${tokens.hebrewDate} / ${tokens.gregorianDate}',
                ),
              ),
              FilterChip(
                label: const Text('פרשות לפי ארץ ישראל'),
                selected: _inIsrael,
                onSelected: (value) => setState(() => _inIsrael = value),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('תוספות לבחירה — מוכנסות במקום הסמן:'),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              ActionChip(
                label: Text('תאריך עברי: ${tokens.hebrewDate}'),
                onPressed: () => _insert(tokens.hebrewDate),
              ),
              ActionChip(
                label: Text('תאריך לועזי: ${tokens.gregorianDate}'),
                onPressed: () => _insert(tokens.gregorianDate),
              ),
              ActionChip(
                label: Text('יום ופרשה: ${tokens.dayAndParsha}'),
                onPressed: () => _insert(tokens.dayAndParsha),
              ),
              ActionChip(
                label: const Text('מספר שיעור הבא'),
                onPressed: _insertNumber,
              ),
              ActionChip(
                label: Text('שנה: ${tokens.hebrewYear}'),
                onPressed: () => _insert(tokens.hebrewYear),
              ),
            ],
          ),
          if (_keyboard)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: _onScreenKeyboard(),
            ),
          if (_audio) ...[
            const SizedBox(height: 20),
            const Text(
              'חיתוך קובץ (רשות)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'הזינו שניות, דקות:שניות או שעות:דקות:שניות. ייווצר עותק נוסף עם הסיומת ״-חתוך״ בהתקן; המקור יישמר.',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('trim-start'),
                    controller: _removeStart,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'מחק מתחילת השיעור',
                      hintText: '0:00',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    key: const ValueKey('trim-end'),
                    controller: _removeEnd,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'מחק מסוף השיעור',
                      hintText: '0:00',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _onScreenKeyboard() {
    const rows = ['1234567890-', 'קראטוןםפ', 'שדגכעיחלךף', 'זסבהנמצתץ'];
    return Column(
      children: [
        for (final row in rows)
          Row(
            children: [
              for (final key in row.characters)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: OutlinedButton(
                      onPressed: () => _insert(key),
                      child: Text(key),
                    ),
                  ),
                ),
            ],
          ),
        Row(
          children: [
            Expanded(
              flex: 4,
              child: OutlinedButton(
                onPressed: () => _insert(' '),
                child: const Text('רווח'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  deleteBeforeSelection(_name);
                  _nameFocus.requestFocus();
                  setState(() {});
                },
                child: const Icon(Icons.backspace_outlined),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summary(_Destination? destination, SessionAccess? access) {
    String filename;
    try {
      filename = _fileName();
    } catch (_) {
      filename = _name.text;
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'בדקו את פרטי ההעלאה',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.audio_file_outlined),
                  title: const Text('קובץ מקור'),
                  subtitle: Text(p.basename(_selected?.path ?? '')),
                ),
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('שם הקובץ ביעד'),
                  subtitle: Text(filename),
                ),
                ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: const Text('תיקיית יעד'),
                  subtitle: Text(destination?.label ?? 'לא נבחרה תיקייה'),
                ),
                if (_audio &&
                    (_removeStart.text.trim().isNotEmpty ||
                        _removeEnd.text.trim().isNotEmpty))
                  ListTile(
                    leading: const Icon(Icons.content_cut),
                    title: const Text('חיתוך עותק בהתקן'),
                    subtitle: Text(
                      'מההתחלה: ${_removeStart.text.isEmpty ? '0' : _removeStart.text} · מהסוף: ${_removeEnd.text.isEmpty ? '0' : _removeEnd.text}',
                    ),
                  ),
              ],
            ),
          ),
          RadioGroup<_UploadAction>(
            groupValue: _action,
            onChanged: (value) {
              if (value != null) setState(() => _action = value);
            },
            child: Column(
              children: [
                RadioListTile<_UploadAction>(
                  value: _UploadAction.keepSource,
                  title: const Text('העלה את הקובץ בלבד'),
                  subtitle: const Text(
                    'השאר את המקור ואת החיבור פעילים להעלאות נוספות',
                  ),
                ),
                RadioListTile<_UploadAction>(
                  value: _UploadAction.deleteSource,
                  title: const Text('העלה ומחק קובץ מקור לחיסכון במקום'),
                  subtitle: const Text(
                    'המחיקה מתבצעת רק לאחר הצלחת ההעלאה וסיום 20 שניות הביטול',
                  ),
                ),
                if (access?.viaPassword == true)
                  RadioListTile<_UploadAction>(
                    value: _UploadAction.logout,
                    title: const Text('העלה והתנתק'),
                    subtitle: const Text(
                      'המקור יישמר. אפשרות התיקון תיסגר עם ההתנתקות',
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'לאחר ההעלאה תוכלו לבטל ולחזור לעריכה במשך 20 שניות, או לסגור מיד את האפשרות באמצעות ×.',
          ),
        ],
      ),
    );
  }
}
