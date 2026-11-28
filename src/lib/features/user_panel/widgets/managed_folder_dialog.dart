import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:kol_hashiurim/services/managed_folder_service.dart';
import 'package:kol_hashiurim/services/scoped_file_system.dart';

/// Full-access tools are scoped to one granted directory. Authorization is
/// refreshed before listing and before every mutation, not only at login.
class ManagedFolderDialog extends StatefulWidget {
  final ScopedFileSystem scope;
  final ScopedFileSystem deviceScope;
  final String title;
  final String relativeExportFolder;
  final Future<void> Function() authorize;

  const ManagedFolderDialog({
    super.key,
    required this.scope,
    required this.deviceScope,
    required this.title,
    required this.relativeExportFolder,
    required this.authorize,
  });

  @override
  State<ManagedFolderDialog> createState() => _ManagedFolderDialogState();
}

class _ManagedFolderDialogState extends State<ManagedFolderDialog> {
  late final ManagedFolderService _service;
  late String _directory;
  late Future<List<FileSystemEntity>> _entries;
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _service = ManagedFolderService(widget.scope, authorize: widget.authorize);
    _directory = widget.scope.rootPath;
    _entries = _list();
  }

  Future<List<FileSystemEntity>> _list() async {
    await widget.authorize();
    return _service.list(_directory);
  }

  void _navigate(String path) => setState(() {
    _directory = path;
    _entries = _list();
  });

  Future<String?> _text(
    String title, {
    String initial = '',
    String? help,
  }) async {
    return showDialog<String>(
      context: context,
      builder: (context) =>
          _FolderTextDialog(title: title, initial: initial, help: help),
    );
  }

  Future<void> _run(Future<void> Function() operation) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await widget.authorize();
      await operation();
      if (mounted) setState(() => _entries = _list());
    } catch (error) {
      if (mounted) setState(() => _message = '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _action(FileSystemEntity entity, String action) async {
    if (action == 'rename') {
      final name = await _text('שינוי שם', initial: p.basename(entity.path));
      if (name == null || name.isEmpty || !mounted) return;
      await _run(() async {
        await _service.rename(entity.path, name);
      });
    } else if (action == 'move') {
      final directory = await _text(
        'העברה לתיקייה',
        help:
            'נתיב יחסי בתוך התיקייה המורשית. נקודה (.) מציינת את התיקייה הראשית.',
        initial: '.',
      );
      if (directory == null || directory.isEmpty || !mounted) return;
      await _run(() async {
        await _service.move(
          entity.path,
          p.join(widget.scope.rootPath, directory),
        );
      });
    } else if (action == 'delete') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('למחוק את הפריט?'),
          content: Text(
            '${p.basename(entity.path)}\nהמחיקה קבועה.${entity is Directory ? ' התיקייה וכל תכולתה יימחקו.' : ''}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('ביטול'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('מחק'),
            ),
          ],
        ),
      );
      if (confirm != true || !mounted) return;
      await _run(() => _service.delete(entity.path));
    } else if (action == 'export' && entity is File) {
      await _run(() async {
        final exported = await _service.copyToDevice(
          sourcePath: entity.path,
          deviceScope: widget.deviceScope,
          relativeFolder: widget.relativeExportFolder,
        );
        if (mounted) {
          setState(
            () => _message =
                'הועתק בהצלחה: ${p.relative(exported.path, from: widget.deviceScope.rootPath)}',
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SizedBox(
        width: 900,
        height: 620,
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.folder_shared_outlined),
              title: Text('ניהול תיקייה — ${widget.title}'),
              subtitle: Text(
                p.relative(_directory, from: widget.scope.rootPath),
              ),
              trailing: IconButton(
                tooltip: 'סגור',
                onPressed: _busy ? null : () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ),
            if (_busy) const LinearProgressIndicator(),
            if (_message != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_message!),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed:
                        _busy || p.equals(_directory, widget.scope.rootPath)
                        ? null
                        : () => _navigate(p.dirname(_directory)),
                    icon: const Icon(Icons.drive_folder_upload_outlined),
                    label: const Text('תיקייה קודמת'),
                  ),
                  TextButton.icon(
                    onPressed: _busy
                        ? null
                        : () async {
                            final name = await _text('תיקייה חדשה');
                            if (name == null || name.isEmpty || !mounted) {
                              return;
                            }
                            await _run(() async {
                              await _service.createDirectory(_directory, name);
                            });
                          },
                    icon: const Icon(Icons.create_new_folder_outlined),
                    label: const Text('תיקייה חדשה'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: FutureBuilder<List<FileSystemEntity>>(
                future: _entries,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('${snapshot.error}'));
                  }
                  final entries = snapshot.data ?? [];
                  if (entries.isEmpty) {
                    return const Center(child: Text('התיקייה ריקה'));
                  }
                  return ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entity = entries[index];
                      return ListTile(
                        leading: Icon(
                          entity is Directory
                              ? Icons.folder_outlined
                              : Icons.insert_drive_file_outlined,
                        ),
                        title: Text(p.basename(entity.path)),
                        onTap: entity is Directory && !_busy
                            ? () => _navigate(entity.path)
                            : null,
                        trailing: PopupMenuButton<String>(
                          enabled: !_busy,
                          tooltip: 'פעולות',
                          onSelected: (action) => _action(entity, action),
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'rename',
                              child: Text('שינוי שם'),
                            ),
                            const PopupMenuItem(
                              value: 'move',
                              child: Text('העברה לתיקייה'),
                            ),
                            if (entity is File)
                              const PopupMenuItem(
                                value: 'export',
                                child: Text('העתק להתקן ושמור מבנה תיקיות'),
                              ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('מחיקה'),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FolderTextDialog extends StatefulWidget {
  final String title;
  final String initial;
  final String? help;
  const _FolderTextDialog({
    required this.title,
    required this.initial,
    this.help,
  });
  @override
  State<_FolderTextDialog> createState() => _FolderTextDialogState();
}

class _FolderTextDialogState extends State<_FolderTextDialog> {
  late final TextEditingController _controller;
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      decoration: InputDecoration(helperText: widget.help, helperMaxLines: 3),
      onSubmitted: (value) => Navigator.pop(context, value.trim()),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('ביטול'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text.trim()),
        child: const Text('אישור'),
      ),
    ],
  );
}
