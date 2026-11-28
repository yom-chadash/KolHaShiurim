import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;

import '../../core/database/database.dart';
import '../../core/providers/providers.dart';
import '../../models/device_info.dart';
import '../../services/scoped_file_system.dart';
import '../user_panel/providers/user_panel_providers.dart';
import '../user_panel/utils/upload_metadata.dart';
import '../user_panel/widgets/audio_preview_panel.dart';
import '../user_panel/widgets/scoped_file_browser.dart';
import 'providers.dart';
import 'guest_upload_validation.dart';

class GuestUploadScreen extends ConsumerStatefulWidget {
  const GuestUploadScreen({super.key});
  @override
  ConsumerState<GuestUploadScreen> createState() => _GuestUploadState();
}

class _GuestUploadState extends ConsumerState<GuestUploadScreen> {
  final _name = TextEditingController();
  final _note = TextEditingController();
  final _trimStart = TextEditingController();
  final _trimEnd = TextEditingController();
  final _player = GlobalKey<AudioPreviewPanelState>();
  List<ConnectedDeviceInfo> _devices = [];
  ConnectedDeviceInfo? _device;
  File? _file;
  String? _destination;
  String? _error;
  DateTime _date = DateTime.now();
  int _step = 0;
  bool _busy = false;
  int _selectionEpoch = 0;
  Future<void> Function()? _authorizeDevice;

  bool get _isAudio =>
      _file != null &&
      ScopedFileSystem.audioExtensions.contains(
        p.extension(_file!.path).toLowerCase(),
      );

  void _clearFile() {
    _file = null;
    _name.clear();
    _note.clear();
    _trimStart.clear();
    _trimEnd.clear();
    _date = DateTime.now();
    _step = 0;
  }

  void _selectFile(File file, int epoch) {
    if (_busy || epoch != _selectionEpoch || _file?.path == file.path) return;
    setState(() {
      _clearFile();
      _file = file;
      _name.text = p.basenameWithoutExtension(file.path);
      _error = null;
    });
  }

  Future<void> _changeDevice(ConnectedDeviceInfo? drive) async {
    if (_busy) return;
    final service = ref.read(deviceServiceProvider);
    final preview = _player.currentState;
    setState(() {
      _busy = true;
      _selectionEpoch++;
      _clearFile();
      _device = drive;
      _authorizeDevice = drive == null
          ? null
          : captureGuestDeviceValidation(service, drive);
      _error = null;
    });
    try {
      await preview?.stop();
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    _trimStart.dispose();
    _trimEnd.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    if (_busy) return;
    final service = ref.read(deviceServiceProvider);
    final preview = _player.currentState;
    setState(() {
      _busy = true;
      _error = null;
      _selectionEpoch++;
      _clearFile();
      _device = null;
      _authorizeDevice = null;
      _devices = [];
    });
    try {
      await preview?.stop();
      final devices = await service.getConnectedDevices();
      if (!mounted) return;
      setState(() {
        _devices = devices;
        _device = devices.length == 1 ? devices.single : null;
        _authorizeDevice = _device == null
            ? null
            : captureGuestDeviceValidation(service, _device!);
        if (devices.isEmpty) {
          _error = 'לא נמצא התקן חיצוני. חבר התקן ולחץ על סריקה.';
        }
      });
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> Function() _destinationValidator(SecuritySetting settings) =>
      captureGuestDestinationValidation(
        database: ref.read(databaseProvider),
        privatePaths: ref.read(privatePathsGuardProvider),
        rootPath: settings.waitingRoomRootPath!,
      );

  Future<void> _chooseDestination(SecuritySetting settings) async {
    final root = settings.waitingRoomRootPath;
    if (root == null || _busy) return;
    final authorize = _destinationValidator(settings);
    try {
      await authorize();
      if (!mounted) return;
      final selected = await showDialog<String>(
        context: context,
        builder: (_) => _DirectoryPicker(root: root, authorize: authorize),
      );
      if (selected != null && mounted) setState(() => _destination = selected);
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    }
  }

  Future<void> _insertNumber(SecuritySetting settings) async {
    if (_busy) return;
    final authorize = _destinationValidator(settings);
    final root = settings.waitingRoomRootPath!;
    final destination = _destination ?? root;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await authorize();
      final scope = ScopedFileSystem(rootPath: root, allowDocuments: true);
      final entries = await scope.list(destination);
      await authorize();
      if (mounted) insertAtSelection(_name, '${nextLectureNumber(entries)} ');
    } catch (error) {
      if (mounted) setState(() => _error = 'לא ניתן לחשב מספר שיעור: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String get _fileName => '${_name.text.trim()}${p.extension(_file!.path)}';

  Future<void> _submit(SecuritySetting settings) async {
    if (_busy || _device == null || _file == null || _authorizeDevice == null) {
      return;
    }
    // Capture every service and form value before the first await. Closing or
    // changing the widget cannot redirect an in-flight submission.
    final checkSourceDevice = _authorizeDevice!;
    final checkDestination = _destinationValidator(settings);
    final media = ref.read(mediaServiceProvider);
    final pendingService = ref.read(pendingUploadServiceProvider.future);
    pendingService.ignore();
    final scope = ScopedFileSystem(
      rootPath: _device!.mountPath,
      allowDocuments: settings.allowDocuments,
    );
    final file = _file!;
    final name = _name.text.trim();
    final note = _note.text;
    final destination = _destination ?? settings.waitingRoomRootPath!;
    final isAudio = _isAudio;
    final trimStart = _trimStart.text;
    final trimEnd = _trimEnd.text;
    final preview = _player.currentState;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await checkSourceDevice();
      await checkDestination();
      var source = await scope.file(file.path);
      // A document must never inherit an audio selection's trim request.
      final removeStart = isAudio
          ? parseTrimDuration(trimStart)
          : Duration.zero;
      final removeEnd = isAudio ? parseTrimDuration(trimEnd) : Duration.zero;
      await preview?.stop();
      if (isAudio &&
          (removeStart > Duration.zero || removeEnd > Duration.zero)) {
        source = await media.trimCopy(
          source: source,
          sourceScope: scope,
          removeStart: removeStart,
          removeEnd: removeEnd,
        );
      }
      await checkSourceDevice();
      await checkDestination();
      final service = await pendingService;
      await service.submit(
        source: source,
        sourceScope: scope,
        destinationDirectory: destination,
        fileName: '$name${p.extension(source.path)}',
        note: note,
        authorizeSource: checkSourceDevice,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('הבקשה נשלחה לאחראי. הקובץ יפורסם רק לאחר אישור.'),
        ),
      );
      setState(_clearFile);
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _next() async {
    if (_busy) return;
    final authorize = _authorizeDevice;
    final epoch = _selectionEpoch;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_step == 0) {
        if (_file == null || authorize == null) {
          throw StateError('יש לבחור קובץ מההתקן.');
        }
        await authorize();
        await _player.currentState?.stop();
      }
      if (_step == 1) {
        if (_name.text.trim().isEmpty) {
          throw const FormatException('יש להזין שם לקובץ.');
        }
        ScopedFileSystem.validateName(_fileName);
        if (_isAudio) {
          parseTrimDuration(_trimStart.text);
          parseTrimDuration(_trimEnd.text);
        }
      }
      if (!mounted || epoch != _selectionEpoch) return;
      setState(() => _step++);
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('שליחת שיעור לחדר המתנה'),
      leading: IconButton(
        tooltip: 'ביטול וחזרה',
        onPressed: _busy ? null : () => context.go('/login'),
        icon: const Icon(Icons.arrow_back),
      ),
    ),
    body: ref
        .watch(securitySettingsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('$error')),
          data: (settings) {
            if (!settings.waitingRoomEnabled ||
                (settings.waitingRoomRootPath?.trim().isEmpty ?? true)) {
              return const Center(child: Text('חדר ההמתנה אינו פעיל.'));
            }
            final tokens = UploadDateTokens.forDate(_date);
            final isAudio = _isAudio;
            final selectionEpoch = _selectionEpoch;
            final authorizeDevice = _authorizeDevice;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    [
                      '1. בחירת הקלטה',
                      '2. הכנת ההקלטה',
                      '3. סיכום ושליחה לאישור',
                    ][_step],
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (_busy) const LinearProgressIndicator(),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                Expanded(
                  child: _step == 0
                      ? Column(
                          children: [
                            Wrap(
                              spacing: 16,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                FilledButton.icon(
                                  onPressed: _busy ? null : _scan,
                                  icon: const Icon(Icons.usb),
                                  label: const Text('סרוק התקנים חיצוניים'),
                                ),
                                if (_devices.isNotEmpty)
                                  DropdownButton<ConnectedDeviceInfo>(
                                    value: _device,
                                    hint: const Text('בחר התקן'),
                                    items: _devices
                                        .map(
                                          (drive) => DropdownMenuItem(
                                            value: drive,
                                            child: Text(drive.mountPath),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: _busy ? null : _changeDevice,
                                  ),
                              ],
                            ),
                            if (_device != null)
                              Expanded(
                                child: ScopedFileBrowser(
                                  key: ValueKey(
                                    '${_device!.mountPath}:${_device!.serialNumber}:$selectionEpoch:${settings.allowDocuments}',
                                  ),
                                  scope: ScopedFileSystem(
                                    rootPath: _device!.mountPath,
                                    allowDocuments: settings.allowDocuments,
                                  ),
                                  initialDirectory: _device!.mountPath,
                                  selectedFile: _file,
                                  onSelected: (file) =>
                                      _selectFile(file, selectionEpoch),
                                  authorize: authorizeDevice,
                                ),
                              )
                            else
                              const Expanded(
                                child: Center(
                                  child: Text(
                                    'הקבצים נבחרים מתוך התקן חיצוני בלבד.',
                                  ),
                                ),
                              ),
                            if (_file != null && isAudio)
                              AudioPreviewPanel(
                                key: _player,
                                file: _file,
                                authorize: authorizeDevice,
                              ),
                          ],
                        )
                      : _step == 1
                      ? ListView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 12,
                          ),
                          children: [
                            TextField(
                              key: const ValueKey('guest-upload-name'),
                              controller: _name,
                              decoration: InputDecoration(
                                labelText: 'שם הקובץ',
                                suffixText: p.extension(_file!.path),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final entry in {
                                  'תאריך עברי': tokens.hebrewDate,
                                  'תאריך לועזי': tokens.gregorianDate,
                                  'יום ופרשה': tokens.dayAndParsha,
                                  'שנה': tokens.hebrewYear,
                                }.entries)
                                  ActionChip(
                                    label: Text('הוסף ${entry.key}'),
                                    onPressed: () => insertAtSelection(
                                      _name,
                                      '${entry.value} ',
                                    ),
                                  ),
                                ActionChip(
                                  label: const Text('מספר שיעור הבא'),
                                  onPressed: _busy
                                      ? null
                                      : () => _insertNumber(settings),
                                ),
                                ActionChip(
                                  label: const Text('בחר תאריך'),
                                  avatar: const Icon(Icons.calendar_month),
                                  onPressed: () async {
                                    final selected = await showDatePicker(
                                      context: context,
                                      initialDate: _date,
                                      firstDate: DateTime(1900),
                                      lastDate: DateTime(2200),
                                    );
                                    if (selected != null && mounted) {
                                      setState(() => _date = selected);
                                    }
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: () => _chooseDestination(settings),
                              icon: const Icon(Icons.folder_open),
                              label: Text(
                                'יעד מבוקש: ${_destination ?? settings.waitingRoomRootPath}',
                              ),
                            ),
                            TextField(
                              controller: _note,
                              maxLength: 2000,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                labelText: 'פרטים על ההקלטה לאחראי (רשות)',
                              ),
                            ),
                            if (isAudio) ...[
                              const Text(
                                'חיתוך לפי שניות או שעות:דקות:שניות. עותק חתוך נוסף יישמר בהתקן; המקור יישמר.',
                              ),
                              TextField(
                                key: const ValueKey('guest-trim-start'),
                                controller: _trimStart,
                                textDirection: TextDirection.ltr,
                                decoration: const InputDecoration(
                                  labelText: 'הסרה מתחילת ההקלטה',
                                ),
                              ),
                              TextField(
                                key: const ValueKey('guest-trim-end'),
                                controller: _trimEnd,
                                textDirection: TextDirection.ltr,
                                decoration: const InputDecoration(
                                  labelText: 'הסרה מסוף ההקלטה',
                                ),
                              ),
                            ],
                          ],
                        )
                      : ListView(
                          padding: const EdgeInsets.all(32),
                          children: [
                            ListTile(
                              title: const Text('שם הקובץ'),
                              subtitle: Text(_fileName),
                            ),
                            ListTile(
                              title: const Text('יעד לאחר אישור'),
                              subtitle: Text(
                                _destination ?? settings.waitingRoomRootPath!,
                              ),
                            ),
                            ListTile(
                              title: const Text('הערה לאחראי'),
                              subtitle: Text(
                                _note.text.isEmpty ? 'ללא הערה' : _note.text,
                              ),
                            ),
                            const Text(
                              'הקובץ יועתק לחדר המתנה פרטי. אחראי העמדה יוכל לאשר או לדחות את הבקשה. המקור בהתקן לא יימחק.',
                            ),
                          ],
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton(
                        onPressed: _busy
                            ? null
                            : () {
                                if (_step == 0) {
                                  context.go('/login');
                                } else {
                                  setState(() => _step--);
                                }
                              },
                        child: const Text('חזור'),
                      ),
                      FilledButton(
                        key: const ValueKey('guest-next'),
                        onPressed: _busy
                            ? null
                            : (_step == 2 ? () => _submit(settings) : _next),
                        child: Text(_step == 2 ? 'שלח לאחראי לאישור' : 'הבא'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
  );
}

class _DirectoryPicker extends StatefulWidget {
  const _DirectoryPicker({required this.root, required this.authorize});
  final String root;
  final Future<void> Function() authorize;
  @override
  State<_DirectoryPicker> createState() => _DirectoryPickerState();
}

class _DirectoryPickerState extends State<_DirectoryPicker> {
  late final _scope = ScopedFileSystem(rootPath: widget.root);
  late String _directory = _scope.rootPath;
  late Future<List<FileSystemEntity>> _entries = _list();
  Future<List<FileSystemEntity>> _list() async {
    await widget.authorize();
    return _scope.list(_directory);
  }

  void _go(String directory) => setState(() {
    _directory = directory;
    _entries = _list();
  });
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('בחירת תיקיית יעד מבוקשת'),
    content: SizedBox(
      width: 560,
      height: 360,
      child: Column(
        children: [
          Text(
            p.equals(_directory, _scope.rootPath)
                ? 'שיעורי הישיבה'
                : p.relative(_directory, from: _scope.rootPath),
          ),
          if (!p.equals(_directory, _scope.rootPath))
            ListTile(
              leading: const Icon(Icons.arrow_upward),
              title: const Text('תיקייה קודמת'),
              onTap: () => _go(p.dirname(_directory)),
            ),
          Expanded(
            child: FutureBuilder<List<FileSystemEntity>>(
              future: _entries,
              builder: (context, snapshot) {
                if (snapshot.hasError) return Text('${snapshot.error}');
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final directories = snapshot.data!
                    .whereType<Directory>()
                    .toList();
                return ListView(
                  children: [
                    for (final directory in directories)
                      ListTile(
                        leading: const Icon(Icons.folder_outlined),
                        title: Text(p.basename(directory.path)),
                        onTap: () => _go(directory.path),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('ביטול'),
      ),
      FilledButton(
        onPressed: () async {
          try {
            await widget.authorize();
            await _scope.resolvePath(_directory);
            if (context.mounted) Navigator.pop(context, _directory);
          } catch (error) {
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('$error')));
            }
          }
        },
        child: const Text('בחר תיקייה זו'),
      ),
    ],
  );
}
