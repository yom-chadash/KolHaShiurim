import 'dart:io';

import 'package:drift/drift.dart' as drift;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kol_hashiurim/core/database/database.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:kol_hashiurim/services/password_service.dart';

class SecuritySettingsCard extends ConsumerWidget {
  const SecuritySettingsCard({super.key});

  Future<void> _update(
    BuildContext context,
    WidgetRef ref,
    SecuritySettingsCompanion setting,
  ) async {
    try {
      if (setting.waitingRoomRootPath.present &&
          setting.waitingRoomRootPath.value != null) {
        await ref
            .read(privatePathsGuardProvider)
            .ensurePublicDirectory(setting.waitingRoomRootPath.value!);
      }
      await ref.read(databaseProvider).updateSecuritySettings(setting);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('שמירת ההגדרה נכשלה: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(securitySettingsProvider)
      .when(
        loading: () => const LinearProgressIndicator(),
        error: (e, _) => Text('שגיאה: $e'),
        data: (settings) => Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'כניסה ואבטחה',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Divider(height: 24),
                ListTile(
                  leading: const Icon(Icons.password),
                  title: const Text('שינוי סיסמת מנהל'),
                  onTap: () => showDialog<void>(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => const _PasswordDialog(),
                  ),
                ),
                SwitchListTile(
                  title: const Text('אפשר גם העלאת מסמכים'),
                  subtitle: const Text(
                    'בנוסף לשמע: PDF, טקסט ומסמכי Office. קבצי הרצה אינם מוצגים.',
                  ),
                  value: settings.allowDocuments,
                  onChanged: (v) => _update(
                    context,
                    ref,
                    SecuritySettingsCompanion(allowDocuments: drift.Value(v)),
                  ),
                ),
                const Divider(height: 24),
                Text(
                  'חדר המתנה',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: const Text('תיקיית יעד ציבורית לשיעורים מאושרים'),
                  subtitle: Text(
                    settings.waitingRoomRootPath ?? 'לא נבחרה תיקייה',
                    textDirection: TextDirection.ltr,
                  ),
                  onTap: () async {
                    final path = await FilePicker.platform.getDirectoryPath(
                      dialogTitle: 'תיקיית הבסיס לשיעורים מאושרים',
                      lockParentWindow: true,
                    );
                    if (path == null || !context.mounted) return;
                    if (!await Directory(path).exists() || !context.mounted) {
                      return;
                    }
                    await _update(
                      context,
                      ref,
                      SecuritySettingsCompanion(
                        waitingRoomRootPath: drift.Value(path),
                      ),
                    );
                  },
                ),
                SwitchListTile(
                  title: const Text('אפשר שליחת שיעורים לחדר המתנה'),
                  subtitle: const Text(
                    'ההקלטות נשמרות בנפרד ומתפרסמות רק לאחר אישור.',
                  ),
                  value: settings.waitingRoomEnabled,
                  onChanged: (v) async {
                    if (v && (settings.waitingRoomRootPath ?? '').isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'יש לבחור תיקיית יעד לפני הפעלת חדר ההמתנה.',
                          ),
                        ),
                      );
                      return;
                    }
                    await _update(
                      context,
                      ref,
                      SecuritySettingsCompanion(
                        waitingRoomEnabled: drift.Value(v),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.admin_panel_settings_outlined),
                  title: const Text('סיסמה נפרדת לאחראי חדר ההמתנה'),
                  subtitle: Text(
                    settings.moderatorPasswordHash == null
                        ? 'טרם הוגדרה'
                        : 'הוגדרה — מעניקה גישה לבקשות בלבד',
                  ),
                  onTap: () => showDialog<void>(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => const _PasswordDialog(moderator: true),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _PasswordDialog extends ConsumerStatefulWidget {
  final bool moderator;
  const _PasswordDialog({this.moderator = false});
  @override
  ConsumerState<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends ConsumerState<_PasswordDialog> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _repeat = TextEditingController();
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final error = PasswordService.validateNewPassword(_new.text);
    if (error != null || _new.text != _repeat.text) {
      setState(() => _error = error ?? 'הסיסמאות אינן זהות.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (!ref.read(authStateProvider).isAdmin) {
        throw StateError('נדרשת כניסת מנהל.');
      }
      if (widget.moderator) {
        final hash = await ref.read(passwordServiceProvider).hash(_new.text);
        await ref
            .read(databaseProvider)
            .updateSecuritySettings(
              SecuritySettingsCompanion(
                moderatorPasswordHash: drift.Value(hash),
              ),
            );
      } else {
        await ref
            .read(authenticationServiceProvider)
            .changeAdministratorPassword(_current.text, _new.text);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.moderator ? 'סיסמת אחראי חדר המתנה' : 'שינוי סיסמת מנהל',
    ),
    content: SizedBox(
      width: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!widget.moderator)
            TextField(
              controller: _current,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'סיסמת מנהל נוכחית'),
            ),
          TextField(
            controller: _new,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'סיסמה חדשה (8 תווים לפחות)',
            ),
          ),
          TextField(
            controller: _repeat,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'הקלדת הסיסמה שוב'),
            onSubmitted: _busy ? null : (_) => _save(),
          ),
          if (_busy) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const Text('ביטול'),
      ),
      FilledButton(onPressed: _busy ? null : _save, child: const Text('שמירה')),
    ],
  );
}
