import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kol_hashiurim/core/database/database.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:kol_hashiurim/services/authentication_service.dart';
import 'package:kol_hashiurim/services/password_service.dart';

class AccountDialog extends ConsumerStatefulWidget {
  final User? user;
  const AccountDialog({super.key, this.user});
  @override
  ConsumerState<AccountDialog> createState() => _AccountDialogState();
}

class _AccountDialogState extends ConsumerState<AccountDialog> {
  late final _name = TextEditingController(text: widget.user?.name);
  late final _details = TextEditingController(
    text: widget.user?.additionalInfo,
  );
  final _login = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  UserAccount? _account;
  String _method = 'device';
  bool _suspended = false;
  bool _loading = true;
  bool _saving = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final user = widget.user;
      final account = user == null
          ? null
          : await ref.read(databaseProvider).getAccount(user.id);
      if (!mounted) return;
      setState(() {
        _account = account;
        _method = account?.loginMethod ?? 'device';
        _suspended = account?.suspended ?? false;
        _login.text = account?.loginName ?? '';
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _details.dispose();
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final needsPassword = _method != 'device';
      var hash = _account?.passwordHash;
      if (_password.text.isNotEmpty) {
        hash = await ref.read(passwordServiceProvider).hash(_password.text);
      }
      if (needsPassword && hash == null) {
        throw ArgumentError('יש להגדיר סיסמה לחשבון.');
      }
      final db = ref.read(databaseProvider);
      await db.transaction(() async {
        final userData = UsersCompanion(
          name: drift.Value(_name.text.trim()),
          additionalInfo: drift.Value(
            _details.text.trim().isEmpty ? null : _details.text.trim(),
          ),
        );
        final int id;
        if (widget.user == null) {
          id = await db.insertUser(userData);
        } else {
          id = widget.user!.id;
          await db.updateUser(userData.copyWith(id: drift.Value(id)));
        }
        await db.saveAccount(
          UserAccountsCompanion(
            userId: drift.Value(id),
            loginName: drift.Value(
              _login.text.trim().isEmpty
                  ? null
                  : AuthenticationService.normalizeLogin(_login.text),
            ),
            passwordHash: drift.Value(hash),
            loginMethod: drift.Value(_method),
            suspended: drift.Value(_suspended),
          ),
        );
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e.toString().contains('UNIQUE')
              ? 'שם הכניסה כבר קיים. בחרו שם אחר.'
              : e.toString(),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.user == null ? 'הוספת משתמש חדש' : 'עריכת משתמש'),
    content: SizedBox(
      width: 520,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(labelText: 'שם מלא'),
                      validator: (v) =>
                          v == null ||
                              v.trim().length < 2 ||
                              v.trim().length > 50
                          ? 'נדרש שם באורך 2–50 תווים.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _details,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'פרטים נוספים (טלפון, שיעור, ועד וכו׳)',
                      ),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      initialValue: _method,
                      decoration: const InputDecoration(
                        labelText: 'שיטת כניסה',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'device',
                          child: Text('התקן מורשה בלבד'),
                        ),
                        DropdownMenuItem(
                          value: 'password',
                          child: Text('שם כניסה וסיסמה'),
                        ),
                        DropdownMenuItem(
                          value: 'either',
                          child: Text('התקן או שם וסיסמה'),
                        ),
                        DropdownMenuItem(
                          value: 'both',
                          child: Text('התקן מורשה וגם סיסמה'),
                        ),
                      ],
                      onChanged: _saving
                          ? null
                          : (v) {
                              if (v != null) setState(() => _method = v);
                            },
                    ),
                    if (_method != 'device') ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _login,
                        decoration: const InputDecoration(
                          labelText: 'שם כניסה ייחודי',
                        ),
                        validator: (v) =>
                            v == null ||
                                v.trim().length < 2 ||
                                v.trim().length > 80
                            ? 'נדרש שם כניסה באורך 2–80 תווים.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        obscureText: true,
                        enableSuggestions: false,
                        autocorrect: false,
                        decoration: InputDecoration(
                          labelText: _account?.passwordHash == null
                              ? 'סיסמה'
                              : 'סיסמה חדשה (ריק לשמירת הקיימת)',
                        ),
                        validator: (v) => (v ?? '').isNotEmpty
                            ? PasswordService.validateNewPassword(v!)
                            : _account?.passwordHash == null
                            ? 'יש לבחור סיסמה בת 8 תווים לפחות.'
                            : null,
                      ),
                    ],
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('השהיית החשבון'),
                      subtitle: const Text(
                        'מונעת כניסה בשתי השיטות בלי למחוק פרטים והרשאות.',
                      ),
                      value: _suspended,
                      onChanged: _saving
                          ? null
                          : (v) => setState(() => _suspended = v),
                    ),
                    const Text(
                      'יעדי ההעלאה והרשאות ניהול הקבצים נקבעים בכפתור „הרשאות” של המשתמש.',
                    ),
                    if (_saving) const LinearProgressIndicator(),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          _error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: const Text('ביטול'),
      ),
      FilledButton(
        onPressed: _saving || _loading ? null : _save,
        child: const Text('שמירה'),
      ),
    ],
  );
}
