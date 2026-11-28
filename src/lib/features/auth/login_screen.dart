import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:kol_hashiurim/models/device_info.dart';
import 'package:kol_hashiurim/services/authentication_service.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _scan() => _run(() async {
    final candidates = await ref
        .read(authStateProvider.notifier)
        .scanAuthorizedDevices();
    if (!mounted) return;
    if (candidates.isEmpty) {
      throw const AuthenticationException(
        'לא נמצא התקן מורשה מחובר. חברו את ההתקן ונסו שוב.',
      );
    }
    final selected = candidates.length == 1
        ? candidates.single
        : await showDialog<DeviceLoginCandidate>(
            context: context,
            builder: (context) => SimpleDialog(
              title: const Text('בחרו את ההתקן שלכם'),
              children: candidates
                  .map(
                    (candidate) => SimpleDialogOption(
                      onPressed: () => Navigator.pop(context, candidate),
                      child: ListTile(
                        title: Text(candidate.user.name),
                        subtitle: Text(
                          candidate.connected.mountPath,
                          textDirection: TextDirection.ltr,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          );
    if (selected == null || !mounted) return;
    var password = '';
    if (selected.requiresPassword) {
      final result = await showDialog<String>(
        context: context,
        builder: (_) => _DevicePasswordDialog(name: selected.user.name),
      );
      if (result == null) return;
      password = result;
    }
    await ref
        .read(authStateProvider.notifier)
        .loginWithDevice(selected.connected, password: password);
  });

  Future<void> _credentials() => _run(() async {
    final drives = await ref.read(deviceServiceProvider).getConnectedDevices();
    if (!mounted) return;
    if (drives.isEmpty) {
      throw const AuthenticationException(
        'חברו התקן חיצוני ובו הקבצים לפני הכניסה.',
      );
    }
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CredentialsDialog(drives: drives),
    );
  });

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(securitySettingsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('העלאת שיעורים'),
        actions: [
          IconButton(
            tooltip: 'ניהול',
            onPressed: _busy ? null : () => context.go('/admin-login'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(32),
            children: [
              Text(
                'ברוכים הבאים לקול השיעורים',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              const Text(
                'בחרו כיצד להתחבר. ההתקן ייסרק רק לאחר לחיצה.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: _busy ? null : _credentials,
                icon: const Icon(Icons.password),
                label: const Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('התחברות באמצעות שם וסיסמה'),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: _busy ? null : _scan,
                icon: const Icon(Icons.usb),
                label: const Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('זיהוי התקן מורשה להעלאת שיעורים'),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed:
                    !_busy && settings.valueOrNull?.waitingRoomEnabled == true
                    ? () => context.go('/guest')
                    : null,
                icon: const Icon(Icons.pending_actions),
                label: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    settings.valueOrNull?.waitingRoomEnabled == true
                        ? 'שליחת שיעור לחדר המתנה ללא כניסה'
                        : 'חדר המתנה — לא הופעל בעמדה',
                  ),
                ),
              ),
              if (settings.valueOrNull?.waitingRoomEnabled == true &&
                  settings.valueOrNull?.moderatorPasswordHash != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: TextButton.icon(
                    onPressed: _busy
                        ? null
                        : () => context.go('/moderator-login'),
                    icon: const Icon(Icons.fact_check_outlined),
                    label: const Text('כניסת אחראי חדר המתנה'),
                  ),
                ),
              if (_busy) ...[
                const SizedBox(height: 24),
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
                const Text(
                  'מתבצעת בדיקת ההתקנים ופרטי הכניסה…',
                  textAlign: TextAlign.center,
                ),
              ],
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CredentialsDialog extends ConsumerStatefulWidget {
  final List<ConnectedDeviceInfo> drives;
  const _CredentialsDialog({required this.drives});
  @override
  ConsumerState<_CredentialsDialog> createState() => _CredentialsDialogState();
}

class _CredentialsDialogState extends ConsumerState<_CredentialsDialog> {
  final _login = TextEditingController();
  final _password = TextEditingController();
  late ConnectedDeviceInfo _drive = widget.drives.first;
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authStateProvider.notifier)
          .loginWithPassword(_login.text, _password.text, _drive);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('כניסה לחשבון'),
    content: SizedBox(
      width: 420,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _login,
              autofocus: true,
              enabled: !_busy,
              decoration: const InputDecoration(labelText: 'שם כניסה'),
              textInputAction: TextInputAction.next,
            ),
            TextField(
              controller: _password,
              obscureText: true,
              enabled: !_busy,
              decoration: const InputDecoration(labelText: 'סיסמה'),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ConnectedDeviceInfo>(
              initialValue: _drive,
              decoration: const InputDecoration(
                labelText: 'ההתקן שבו נמצאות ההקלטות',
              ),
              items: widget.drives
                  .map(
                    (d) => DropdownMenuItem(
                      value: d,
                      child: Text(
                        d.mountPath,
                        textDirection: TextDirection.ltr,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: _busy
                  ? null
                  : (value) {
                      if (value != null) setState(() => _drive = value);
                    },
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
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const Text('ביטול'),
      ),
      FilledButton(
        onPressed: _busy ? null : _submit,
        child: const Text('התחברות'),
      ),
    ],
  );
}

class _DevicePasswordDialog extends StatefulWidget {
  final String name;
  const _DevicePasswordDialog({required this.name});
  @override
  State<_DevicePasswordDialog> createState() => _DevicePasswordDialogState();
}

class _DevicePasswordDialogState extends State<_DevicePasswordDialog> {
  final _controller = TextEditingController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('סיסמה עבור ${widget.name}'),
    content: TextField(
      controller: _controller,
      obscureText: true,
      autofocus: true,
      decoration: const InputDecoration(labelText: 'סיסמה'),
      onSubmitted: (value) => Navigator.pop(context, value),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('ביטול'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text),
        child: const Text('כניסה'),
      ),
    ],
  );
}
