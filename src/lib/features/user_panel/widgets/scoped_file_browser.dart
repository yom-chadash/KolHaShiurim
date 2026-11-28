import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:kol_hashiurim/services/scoped_file_system.dart';

/// An in-app browser whose navigation and returned files are scoped by the
/// filesystem service. It never invokes the unrestricted system file picker.
class ScopedFileBrowser extends StatefulWidget {
  final ScopedFileSystem scope;
  final String initialDirectory;
  final File? selectedFile;
  final ValueChanged<File> onSelected;
  final int refreshToken;
  final Future<void> Function()? authorize;

  const ScopedFileBrowser({
    super.key,
    required this.scope,
    required this.initialDirectory,
    required this.selectedFile,
    required this.onSelected,
    this.refreshToken = 0,
    this.authorize,
  });

  @override
  State<ScopedFileBrowser> createState() => _ScopedFileBrowserState();
}

class _ScopedFileBrowserState extends State<ScopedFileBrowser> {
  late String _directory;
  late Future<List<FileSystemEntity>> _entries;
  int _selectionRequest = 0;

  @override
  void initState() {
    super.initState();
    _directory = widget.initialDirectory;
    _entries = _list();
  }

  Future<List<FileSystemEntity>> _list() async {
    await widget.authorize?.call();
    return widget.scope.list(_directory);
  }

  @override
  void didUpdateWidget(covariant ScopedFileBrowser oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scope.rootPath != oldWidget.scope.rootPath ||
        widget.initialDirectory != oldWidget.initialDirectory) {
      _selectionRequest++;
      _directory = widget.initialDirectory;
      _entries = _list();
    } else if (widget.refreshToken != oldWidget.refreshToken ||
        widget.scope.allowDocuments != oldWidget.scope.allowDocuments) {
      _entries = _list();
    }
  }

  void _navigate(String directory) {
    setState(() {
      _directory = directory;
      _entries = _list();
    });
  }

  Future<void> _select(File file) async {
    final request = ++_selectionRequest;
    try {
      await widget.authorize?.call();
      final safeFile = await widget.scope.file(file.path);
      if (mounted && request == _selectionRequest) widget.onSelected(safeFile);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
      _navigate(_directory);
    }
  }

  @override
  Widget build(BuildContext context) {
    final relative = p.relative(_directory, from: widget.scope.rootPath);
    final atRoot = p.equals(
      p.normalize(_directory),
      p.normalize(widget.scope.rootPath),
    );
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.usb),
            title: Text(relative == '.' ? 'תיקיית המקור בהתקן' : relative),
            subtitle: const Text('מוצגים רק הקבצים המותרים בהתקן החיצוני'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'תיקייה ראשית',
                  onPressed: atRoot
                      ? null
                      : () => _navigate(widget.scope.rootPath),
                  icon: const Icon(Icons.home_outlined),
                ),
                IconButton(
                  tooltip: 'תיקייה קודמת',
                  onPressed: atRoot
                      ? null
                      : () => _navigate(p.dirname(_directory)),
                  icon: const Icon(Icons.drive_folder_upload_outlined),
                ),
                IconButton(
                  tooltip: 'רענן קבצים',
                  onPressed: () => _navigate(_directory),
                  icon: const Icon(Icons.refresh),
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
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'לא ניתן לפתוח את התיקייה. ודאו שההתקן מחובר.\n${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: () => _navigate(widget.scope.rootPath),
                            child: const Text('חזור לתיקיית המקור'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final entries = snapshot.data ?? [];
                if (entries.isEmpty) {
                  return const Center(
                    child: Text('אין קבצים מתאימים בתיקייה זו'),
                  );
                }
                return ListView.builder(
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entity = entries[index];
                    final isDirectory = entity is Directory;
                    final selected =
                        !isDirectory &&
                        widget.selectedFile?.path == entity.path;
                    return ListTile(
                      key: ValueKey(entity.path),
                      selected: selected,
                      selectedTileColor: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                      leading: Icon(
                        isDirectory
                            ? Icons.folder_outlined
                            : Icons.audio_file_outlined,
                      ),
                      title: Text(p.basename(entity.path)),
                      trailing: Icon(
                        isDirectory
                            ? Icons.chevron_left
                            : selected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                      ),
                      onTap: () => isDirectory
                          ? _navigate(entity.path)
                          : _select(entity as File),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
