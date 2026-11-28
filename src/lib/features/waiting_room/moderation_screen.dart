import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/launch_mode.dart';
import '../../core/providers/providers.dart';
import '../user_panel/widgets/audio_preview_panel.dart';
import 'providers.dart';

class ModeratorLoginScreen extends ConsumerStatefulWidget {
  const ModeratorLoginScreen({super.key});
  @override
  ConsumerState<ModeratorLoginScreen> createState() => _ModeratorLoginState();
}

class _ModeratorLoginState extends ConsumerState<ModeratorLoginScreen> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authenticationServiceProvider)
          .authenticateModerator(_password.text);
      if (!mounted) return;
      _password.clear();
      ref.read(moderatorSessionProvider.notifier).state = true;
      context.go('/moderation');
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('כניסת אחראי חדר המתנה'),
      leading: IconButton(
        onPressed: _busy ? null : () => context.go('/login'),
        icon: const Icon(Icons.arrow_back),
      ),
    ),
    body: Center(
      child: SizedBox(
        width: 420,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(24),
          children: [
            const Text('גישה לאישור ולדחיית בקשות בלבד.'),
            const SizedBox(height: 16),
            TextField(
              controller: _password,
              obscureText: true,
              autofocus: true,
              enabled: !_busy,
              decoration: const InputDecoration(
                labelText: 'סיסמת אחראי חדר המתנה',
              ),
              onSubmitted: (_) => _login(),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _login,
              child: const Text('כניסה'),
            ),
            if (_busy) const LinearProgressIndicator(),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
    ),
  );
}

class ModerationScreen extends ConsumerStatefulWidget {
  const ModerationScreen({super.key, this.embedded = false});
  final bool embedded;
  @override
  ConsumerState<ModerationScreen> createState() => _ModerationState();
}

class _ModerationState extends ConsumerState<ModerationScreen> {
  int? _busyId;
  File? _preview;
  final _player = GlobalKey<AudioPreviewPanelState>();

  Future<void> _action(PendingUpload request, {required bool approve}) async {
    if (_busyId != null) return;
    if (!approve) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('דחיית הבקשה'),
          content: Text(
            'למחוק את העותק הממתין של ${request.fileName}? קובץ המקור של המקליט נשמר.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('ביטול'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('דחה ומחק'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() => _busyId = request.id);
    try {
      await _player.currentState?.stop();
      final service = await ref.read(pendingUploadServiceProvider.future);
      if (approve) {
        await service.approve(request.id);
      } else {
        await service.reject(request.id);
      }
      if (mounted) {
        setState(() => _preview = null);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              approve ? 'הבקשה אושרה והקובץ פורסם.' : 'הבקשה נדחתה.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _listen(PendingUpload request) async {
    try {
      final service = await ref.read(pendingUploadServiceProvider.future);
      final file = await service.preview(request.id);
      if (mounted) setState(() => _preview = file);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  Future<void> _recover(PendingUpload request) async {
    if (_busyId != null) return;
    setState(() => _busyId = request.id);
    try {
      final service = await ref.read(pendingUploadServiceProvider.future);
      await service.recover(request.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'מצב הבקשה שוחזר. קובץ שכבר פורסם אומת; בקשה שטרם פורסמה חזרה להמתנה.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final requests = ref.watch(pendingUploadsProvider);
    final body = Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'הקבצים נשמרים בהמתנה פרטית. רק אישור מפרסם אותם בתיקיית היעד.',
          ),
        ),
        if (_preview != null) AudioPreviewPanel(key: _player, file: _preview),
        if (_busyId != null) const LinearProgressIndicator(),
        Expanded(
          child: requests.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('$error')),
            data: (rows) => rows.isEmpty
                ? const Center(child: Text('אין בקשות ממתינות.'))
                : ListView.builder(
                    itemCount: rows.length,
                    itemBuilder: (context, index) {
                      final row = rows[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 6,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                row.fileName,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text('יעד: ${row.destinationDirectory}'),
                              Text('נשלח: ${row.submittedAt.toLocal()}'),
                              if (row.note.isNotEmpty)
                                Text('הערה: ${row.note}'),
                              if (row.state != 'pending')
                                const Text(
                                  'הבקשה נמצאת בטיפול. אם התהליך הופסק, ניתן לשחזר את מצבה.',
                                ),
                              Wrap(
                                spacing: 12,
                                children: [
                                  if (row.state != 'pending')
                                    OutlinedButton.icon(
                                      onPressed: _busyId != null
                                          ? null
                                          : () => _recover(row),
                                      icon: const Icon(Icons.restore),
                                      label: const Text('שחזור פעולה שנקטעה'),
                                    ),
                                  TextButton.icon(
                                    onPressed: _busyId != null
                                        ? null
                                        : () => _listen(row),
                                    icon: const Icon(Icons.play_arrow),
                                    label: const Text('האזנה'),
                                  ),
                                  FilledButton.icon(
                                    onPressed:
                                        _busyId != null ||
                                            row.state != 'pending'
                                        ? null
                                        : () => _action(row, approve: true),
                                    icon: const Icon(Icons.check),
                                    label: const Text('אשר ופרסם'),
                                  ),
                                  TextButton.icon(
                                    onPressed:
                                        _busyId != null ||
                                            row.state != 'pending'
                                        ? null
                                        : () => _action(row, approve: false),
                                    icon: const Icon(Icons.delete_outline),
                                    label: const Text('דחה'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(
        title: const Text('חדר המתנה'),
        actions: [
          TextButton.icon(
            onPressed: _busyId != null
                ? null
                : () {
                    ref.read(moderatorSessionProvider.notifier).state = false;
                    context.go(
                      ref.read(authStateProvider).isAdmin ? '/admin' : '/login',
                    );
                  },
            icon: const Icon(Icons.logout),
            label: const Text('יציאה'),
          ),
        ],
      ),
      body: body,
    );
  }
}
