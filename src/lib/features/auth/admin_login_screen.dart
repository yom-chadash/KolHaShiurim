import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kol_hashiurim/core/launch_mode.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:kol_hashiurim/services/password_service.dart';

class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({super.key});
  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends ConsumerState<AdminLoginScreen> {
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit(bool setup) async {
    if (_busy) return;
    if (setup) {
      final error = PasswordService.validateNewPassword(_password.text);
      if (error != null || _password.text != _confirmation.text) {
        setState(() => _error = error ?? 'הסיסמאות אינן זהות.');
        return;
      }
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final notifier = ref.read(authStateProvider.notifier);
      if (setup) {
        await notifier.setupAdmin(_password.text);
      } else {
        await notifier.loginAsAdmin(_password.text);
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(securitySettingsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('כניסת מנהל'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'חזרה',
          onPressed: _busy ? null : () => context.go('/login'),
        ),
      ),
      body: Center(
        child: SizedBox(
          width: 440,
          child: settings.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('שגיאה בטעינת הגדרות: $e'),
            data: (security) {
              final setup = security.adminPasswordHash == null;
              if (setup && !ref.watch(adminLaunchProvider)) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'טרם הוגדרה סיסמת מנהל. יש לפתוח את יישום הניהול ולהגדיר סיסמה לפני שימוש בעמדה.',
                    textAlign: TextAlign.center,
                  ),
                );
              }
              return ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    setup ? 'הגדרת סיסמת מנהל ראשונה' : 'ניהול העמדה',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _password,
                    obscureText: true,
                    autofocus: true,
                    enabled: !_busy,
                    decoration: InputDecoration(
                      labelText: setup
                          ? 'סיסמה חדשה (8 תווים לפחות)'
                          : 'סיסמת מנהל',
                    ),
                    onSubmitted: setup ? null : (_) => _submit(false),
                  ),
                  if (setup)
                    TextField(
                      controller: _confirmation,
                      obscureText: true,
                      enabled: !_busy,
                      decoration: const InputDecoration(
                        labelText: 'הקלדת הסיסמה שוב',
                      ),
                      onSubmitted: (_) => _submit(true),
                    ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _busy ? null : () => _submit(setup),
                    child: Text(setup ? 'הגדרה וכניסה לניהול' : 'כניסה'),
                  ),
                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: LinearProgressIndicator(),
                    ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
