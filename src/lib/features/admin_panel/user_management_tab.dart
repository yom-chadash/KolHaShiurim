import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kol_hashiurim/core/database/database.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:kol_hashiurim/services/log_service.dart';
import 'package:kol_hashiurim/features/admin_panel/widgets/account_dialog.dart';
import 'package:path/path.dart' as path;

class UserManagementTab extends ConsumerWidget {
  const UserManagementTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(allUsersProvider);
    final accounts =
        ref.watch(allAccountsProvider).valueOrNull ?? <UserAccount>[];
    final logService = ref.read(logServiceProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('הוסף משתמש'),
        onPressed: () {
          logService.logUserActivity('Admin opened "Add User" dialog.');
          _showUserDialog(context, ref);
        },
      ),
      body: usersAsync.when(
        data: (users) => ListView.builder(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            final policies = accounts.where((a) => a.userId == user.id);
            final account = policies.isEmpty ? null : policies.first;
            String subtitleText = account?.suspended == true
                ? 'חשבון מושהה'
                : 'חשבון פעיל';
            if (account?.loginName != null) {
              subtitleText += ' • ${account!.loginName}';
            }
            if (user.additionalInfo != null &&
                user.additionalInfo!.isNotEmpty) {
              subtitleText += '\nפרטים נוספים: ${user.additionalInfo}';
            }
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                leading: const Icon(Icons.person),
                title: Text(
                  user.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(subtitleText),
                isThreeLine:
                    user.additionalInfo != null &&
                    user.additionalInfo!.isNotEmpty,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      child: const Text('הרשאות'),
                      onPressed: () {
                        logService.logUserActivity(
                          'Admin opened permissions dialog for user: ${user.name}',
                        );
                        _showPermissionsDialog(context, ref, user);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: Theme.of(context).colorScheme.error,
                      tooltip: 'מחק משתמש',
                      onPressed: () => _showDeleteConfirmation(
                        context,
                        'משתמש',
                        user.name,
                        () async {
                          try {
                            await ref
                                .read(databaseProvider)
                                .deleteUser(user.id);
                            logService.logUserActivity(
                              'Admin deleted user: ${user.name} (ID: ${user.id})',
                            );
                          } catch (e, st) {
                            logService.logError(
                              'Failed to delete user: ${user.name}',
                              e,
                              st,
                            );
                            if (context.mounted) {
                              String errorMessage = 'שגיאה במחיקת משתמש.';
                              if (e.toString().contains(
                                'FOREIGN KEY constraint failed',
                              )) {
                                errorMessage =
                                    'לא ניתן למחוק משתמש המשוייך להתקן. יש למחוק את ההתקן תחילה.';
                              }
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(errorMessage),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
                onTap: () {
                  logService.logUserActivity(
                    'Admin opened "Edit User" dialog for user: ${user.name}',
                  );
                  _showUserDialog(context, ref, user: user);
                },
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) {
          logService.logError('Error loading users data', e, st);
          return Center(child: Text('Error: $e'));
        },
      ),
    );
  }

  void _showUserDialog(BuildContext context, WidgetRef ref, {User? user}) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AccountDialog(user: user),
    );
  }

  void _showPermissionsDialog(BuildContext context, WidgetRef ref, User user) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _PermissionsDialog(user: user),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    String itemType,
    String itemName,
    VoidCallback onDelete,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('אישור מחיקה'),
        content: Text(
          'האם למחוק את ה$itemType "$itemName"?\nפעולה זו אינה הפיכה.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('ביטול'),
          ),
          FilledButton.tonal(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.errorContainer,
              foregroundColor: Theme.of(context).colorScheme.onErrorContainer,
            ),
            onPressed: () {
              onDelete();
              Navigator.of(context).pop();
            },
            child: const Text('מחק'),
          ),
        ],
      ),
    );
  }
}

class _PermissionsDialog extends ConsumerStatefulWidget {
  final User user;
  const _PermissionsDialog({required this.user});

  @override
  ConsumerState<_PermissionsDialog> createState() => _PermissionsDialogState();
}

class _PermissionsDialogState extends ConsumerState<_PermissionsDialog> {
  Set<int> _selectedRabbiIds = {};
  Map<int, List<TextEditingController>> _pathControllers = {};
  bool _isLoading = true;
  Map<int, Set<String>> _manageablePaths = {};
  late final LogService _logService;

  @override
  void initState() {
    super.initState();
    _logService = ref.read(logServiceProvider);
    _loadInitialPermissions();
  }

  @override
  void dispose() {
    for (var controllerList in _pathControllers.values) {
      for (var controller in controllerList) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  Future<void> _loadInitialPermissions() async {
    _logService.logInfo(
      'Loading initial permissions for user: ${widget.user.name}',
    );
    try {
      final initialPermissions = await ref
          .read(databaseProvider)
          .getPermissionsForUser(widget.user.id);

      final db = ref.read(databaseProvider);
      final policies = await (db.select(
        db.permissionPolicies,
      )..where((policy) => policy.userId.equals(widget.user.id))).get();
      _manageablePaths = {};
      for (final policy in policies) {
        if (policy.canManage) {
          _manageablePaths
              .putIfAbsent(policy.rabbiId, () => <String>{})
              .add(AppDatabase.normalizePermissionPath(policy.specificPath));
        }
      }
      if (mounted) {
        final newSelectedIds = <int>{};
        final newControllers = <int, List<TextEditingController>>{};

        for (final p in initialPermissions) {
          newSelectedIds.add(p.rabbiId);
          final rawPathData = p.specificPath;
          List<String?> paths = [];
          if (rawPathData != null && rawPathData.isNotEmpty) {
            try {
              final decoded = json.decode(rawPathData) as List;
              paths = decoded.map((e) => e as String?).toList();
            } catch (e) {
              paths.add(rawPathData);
            }
          }
          newControllers[p.rabbiId] = paths
              .map((path) => TextEditingController(text: path))
              .toList();
        }

        setState(() {
          _selectedRabbiIds = newSelectedIds;
          _pathControllers = newControllers;
          _isLoading = false;
        });
        _logService.logInfo(
          'Initial permissions loaded successfully for user: ${widget.user.name}',
        );
      }
    } catch (e, st) {
      _logService.logError(
        'Failed to load initial permissions for user: ${widget.user.name}',
        e,
        st,
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('שגיאה בטעינת הרשאות: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  void _addPathController(int rabbiId) {
    setState(() {
      _pathControllers[rabbiId]!.add(TextEditingController());
    });
  }

  void _removePathController(int rabbiId, int index) {
    setState(() {
      _pathControllers[rabbiId]![index].dispose();
      _pathControllers[rabbiId]!.removeAt(index);
    });
  }

  Future<void> _pickSpecificPath(Rabbi rabbi, int pathIndex) async {
    _logService.logUserActivity(
      'Admin picking specific path for rabbi: ${rabbi.name}',
    );

    String? initialDirectory = rabbi.targetPath;

    // Safety Check: Verify directory exists. If not, set initialDirectory to null
    // to let the OS picker open at the default location instead of crashing.
    if (initialDirectory.isNotEmpty) {
      final dir = Directory(initialDirectory);
      if (!await dir.exists()) {
        _logService.logWarning(
          'Initial directory does not exist: $initialDirectory. Using default picker location.',
        );
        initialDirectory = null;
      }
    } else {
      initialDirectory = null;
    }

    try {
      final selectedDirectory = await FilePicker.platform.getDirectoryPath(
        initialDirectory: initialDirectory,
        lockParentWindow: true,
        dialogTitle: 'בחר תיקיית יעד ספציפית עבור ${rabbi.name}',
      );

      if (selectedDirectory == null) {
        // User cancelled
        return;
      }

      // We must check relation to base path from the Rabbi object,
      // not necessarily the one we used as initialDir (since user might have navigated elsewhere)
      if (!path.equals(
            path.normalize(selectedDirectory),
            path.normalize(rabbi.targetPath),
          ) &&
          !path.isWithin(
            path.normalize(rabbi.targetPath),
            path.normalize(selectedDirectory),
          )) {
        if (mounted) {
          _logService.logWarning(
            'Selected directory ($selectedDirectory) is not within rabbi\'s base path (${rabbi.targetPath}).',
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('יש לבחור תיקיה בתוך תיקיית הרב המוגדרת.'),
            ),
          );
        }
        return;
      }

      String relativePath = selectedDirectory.substring(
        rabbi.targetPath.length,
      );
      relativePath = relativePath.replaceAll(r'\', '/');
      if (relativePath.startsWith('/')) {
        relativePath = relativePath.substring(1);
      }
      if (relativePath.endsWith('/')) {
        relativePath = relativePath.substring(0, relativePath.length - 1);
      }

      if (mounted) {
        _logService.logInfo(
          'Selected relative path for rabbi ${rabbi.name}: $relativePath',
        );
        _pathControllers[rabbi.id]?[pathIndex].text = relativePath;
        setState(() {});
      }
    } catch (e, st) {
      _logService.logError('Failed to pick directory', e, st);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('שגיאה בפתיחת בוחר הקבצים. בדוק את הלוגים.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final allRabbis = ref.watch(allRabbisProvider);

    return AlertDialog(
      title: Text('עריכת הרשאות עבור ${widget.user.name}'),
      content: SizedBox(
        width: double.maxFinite,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : allRabbis.when(
                data: (rabbis) => ListView(
                  shrinkWrap: true,
                  children: rabbis.map<Widget>((rabbi) {
                    final isSelected = _selectedRabbiIds.contains(rabbi.id);
                    if (isSelected && _pathControllers[rabbi.id] == null) {
                      _pathControllers[rabbi.id] = [];
                    }

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CheckboxListTile(
                          value: isSelected,
                          title: Text(rabbi.name),
                          subtitle: Text(
                            'נתיב בסיס: ${rabbi.targetPath}',
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.right,
                          ),
                          controlAffinity: ListTileControlAffinity.leading,
                          onChanged: (checked) {
                            setState(() {
                              if (checked == true) {
                                _selectedRabbiIds.add(rabbi.id);
                                _pathControllers[rabbi.id] = [];
                                _logService.logInfo(
                                  'Admin selected rabbi ${rabbi.name} for user ${widget.user.name}.',
                                );
                              } else {
                                _selectedRabbiIds.remove(rabbi.id);
                                _pathControllers
                                    .remove(rabbi.id)
                                    ?.forEach((c) => c.dispose());
                                _pathControllers.remove(rabbi.id);
                                _logService.logInfo(
                                  'Admin deselected rabbi ${rabbi.name} for user ${widget.user.name}.',
                                );
                              }
                            });
                          },
                        ),
                        if (isSelected)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              16.0,
                              0,
                              16.0,
                              8.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_pathControllers[rabbi.id]!.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 8.0,
                                    ),
                                    child: Text(
                                      'למשתמש תהיה גישה לכל תיקיית הבסיס של הרב.',
                                      style: TextStyle(
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ),
                                if (_pathControllers[rabbi.id]!.isEmpty)
                                  CheckboxListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: const Text(
                                      'הרשאת ניהול קבצים בתיקיית הבסיס',
                                    ),
                                    subtitle: const Text(
                                      'קריאה, שינוי שם, העברה ומחיקה; ללא סימון — העלאה בלבד.',
                                    ),
                                    value:
                                        _manageablePaths[rabbi.id]?.contains(
                                          '',
                                        ) ??
                                        false,
                                    onChanged: (value) => setState(() {
                                      final paths = _manageablePaths
                                          .putIfAbsent(
                                            rabbi.id,
                                            () => <String>{},
                                          );
                                      value == true
                                          ? paths.add('')
                                          : paths.remove('');
                                    }),
                                  ),
                                ..._pathControllers[rabbi.id]!.asMap().entries.map((
                                  entry,
                                ) {
                                  int idx = entry.key;
                                  TextEditingController controller =
                                      entry.value;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4.0,
                                    ),
                                    child: Column(
                                      children: [
                                        TextFormField(
                                          controller: controller,
                                          onChanged: (_) => setState(() {}),
                                          decoration: InputDecoration(
                                            labelText: 'נתיב משנה ${idx + 1}',
                                            hintText:
                                                'תשפ״ד/שיעורים (ריק = תיקיית הבסיס)',
                                            border: const OutlineInputBorder(),
                                            suffixIcon: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.folder_open,
                                                  ),
                                                  onPressed: () =>
                                                      _pickSpecificPath(
                                                        rabbi,
                                                        idx,
                                                      ),
                                                  tooltip:
                                                      'בחר תיקיה מתוך תיקיית הרב',
                                                ),
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.delete_outline,
                                                  ),
                                                  onPressed: () =>
                                                      _removePathController(
                                                        rabbi.id,
                                                        idx,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          textAlign: TextAlign.start,
                                          textDirection: TextDirection.ltr,
                                        ),
                                        CheckboxListTile(
                                          contentPadding: EdgeInsets.zero,
                                          title: const Text(
                                            'ניהול קבצים בנתיב זה',
                                          ),
                                          value:
                                              _manageablePaths[rabbi.id]?.contains(
                                                AppDatabase.normalizePermissionPath(
                                                  controller.text,
                                                ),
                                              ) ??
                                              false,
                                          onChanged: (value) => setState(() {
                                            final paths = _manageablePaths
                                                .putIfAbsent(
                                                  rabbi.id,
                                                  () => <String>{},
                                                );
                                            final key =
                                                AppDatabase.normalizePermissionPath(
                                                  controller.text,
                                                );
                                            value == true
                                                ? paths.add(key)
                                                : paths.remove(key);
                                          }),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  onPressed: () => _addPathController(rabbi.id),
                                  icon: const Icon(Icons.add),
                                  label: const Text('הוסף הגבלת תיקיה'),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  }).toList(),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) {
                  _logService.logError(
                    'Error loading rabbis for permissions dialog',
                    e,
                    st,
                  );
                  return Center(child: Text('שגיאה בטעינת רבנים: $e'));
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            _logService.logUserActivity(
              'Admin cancelled permissions dialog for user: ${widget.user.name}.',
            );
            Navigator.of(context).pop();
          },
          child: const Text('ביטול'),
        ),
        FilledButton(
          onPressed: _isLoading
              ? null
              : () async {
                  setState(() => _isLoading = true);
                  final permissionsToSet = <int, List<String?>>{};
                  for (final rabbiId in _selectedRabbiIds) {
                    final controllers = _pathControllers[rabbiId]!;
                    permissionsToSet[rabbiId] = controllers
                        .map((c) => c.text)
                        .toList();
                  }
                  try {
                    await ref
                        .read(databaseProvider)
                        .setPermissionsForUser(
                          widget.user.id,
                          permissionsToSet,
                          manageablePaths: _manageablePaths,
                        );
                    _logService.logUserActivity(
                      'Admin set permissions for user ${widget.user.name} (ID: ${widget.user.id}). Permissions: $permissionsToSet',
                    );
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                  } catch (e, st) {
                    _logService.logError(
                      'Failed to set permissions for user: ${widget.user.name}',
                      e,
                      st,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('שגיאה בשמירת הרשאות: $e')),
                    );
                    setState(() => _isLoading = false);
                  }
                },
          child: const Text('שמור'),
        ),
      ],
    );
  }
}
