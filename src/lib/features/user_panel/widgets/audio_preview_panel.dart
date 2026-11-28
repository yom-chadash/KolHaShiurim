import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:kol_hashiurim/core/providers/providers.dart';
import 'package:kol_hashiurim/features/user_panel/providers/user_panel_providers.dart';
import 'package:kol_hashiurim/features/user_panel/utils/upload_metadata.dart';
import 'package:kol_hashiurim/services/media_service.dart';
import 'package:kol_hashiurim/services/log_service.dart';

class AudioPreviewPanel extends ConsumerStatefulWidget {
  final File? file;
  final Future<void> Function()? authorize;

  const AudioPreviewPanel({super.key, required this.file, this.authorize});

  @override
  ConsumerState<AudioPreviewPanel> createState() => AudioPreviewPanelState();
}

class AudioPreviewPanelState extends ConsumerState<AudioPreviewPanel> {
  late final AudioPlayer _player;
  late final LogService _logger;
  MediaPreview? _preview;
  Duration? _duration;
  bool _loading = false;
  String? _error;
  double _speed = 1;
  double? _dragPosition;
  Future<void> _change = Future<void>.value();
  StreamSubscription<PlayerException>? _errors;

  @override
  void initState() {
    super.initState();
    _logger = ref.read(logServiceProvider);
    _player = AudioPlayer();
    _errors = _player.errorStream.listen((error) {
      if (mounted && !_loading) {
        setState(() => _error = 'לא ניתן להשמיע את הקובץ: ${error.message}');
      }
    });
    _queueLoad();
  }

  @override
  void didUpdateWidget(covariant AudioPreviewPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.file?.path != oldWidget.file?.path) _queueLoad();
  }

  void _queueLoad() {
    final file = widget.file;
    final authorize = widget.authorize;
    _change = _change.then((_) => _load(file, authorize));
  }

  Future<void> _load(File? file, Future<void> Function()? authorize) async {
    if (!mounted || widget.file?.path != file?.path) return;
    setState(() {
      _loading = file != null;
      _error = null;
      _duration = null;
      _dragPosition = null;
    });
    try {
      await _player.stop();
      await _preview?.dispose();
      _preview = null;
      if (file == null || !mounted) return;
      await authorize?.call();
      if (!mounted || widget.file?.path != file.path) return;
      final media = ref.read(mediaServiceProvider);
      Duration? duration;
      try {
        duration = await _player.setFilePath(file.path);
        // Some Windows codecs report zero for a valid WAV. Ask the media
        // service to inspect its header rather than displaying a false 00:00.
        if (duration == null || duration <= Duration.zero) {
          duration = await media.duration(file);
        }
      } catch (_) {
        await _player.stop();
        if (!mounted || widget.file?.path != file.path) return;
        _preview = await media.preparePreview(file, decoderFailed: true);
        duration = await _player.setFilePath(_preview!.file.path);
        if (duration == null || duration <= Duration.zero) {
          duration = _preview!.duration;
        }
      }
      if (mounted) setState(() => _duration = duration);
    } catch (error, stack) {
      if (mounted) {
        _logger.logError('Audio preview failed', error, stack);
        setState(() => _error = 'לא ניתן להשמיע את הקובץ. $error');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Await native player release before a copy, trim or source deletion.
  Future<void> stop() async {
    await _change;
    await _player.stop();
  }

  @override
  void dispose() {
    unawaited(_errors?.cancel());
    unawaited(
      _change
          .whenComplete(() async {
            try {
              await _player.dispose();
            } finally {
              // Loading may have produced a new temporary preview while the widget
              // was closing, so inspect it after the queued load has completed.
              await _preview?.dispose();
              _preview = null;
            }
          })
          .catchError((Object error, StackTrace stack) {
            _logger.logError('Audio preview cleanup failed', error, stack);
          }),
    );
    super.dispose();
  }

  Future<void> _togglePlayback() async {
    try {
      if (_player.playing) {
        await _player.pause();
      } else {
        await widget.authorize?.call();
        if (!mounted) return;
        if (_player.processingState == ProcessingState.completed) {
          await _player.seek(Duration.zero);
        }
        unawaited(
          _player.play().catchError((Object error) {
            if (mounted) setState(() => _error = 'השמעה נכשלה: $error');
          }),
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = 'השמעה נכשלה: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.file == null) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_loading) const LinearProgressIndicator(),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            StreamBuilder<PlayerState>(
              stream: _player.playerStateStream,
              builder: (context, state) => Row(
                children: [
                  IconButton.filledTonal(
                    tooltip: state.data?.playing == true ? 'השהה' : 'השמע',
                    onPressed: _loading || _error != null
                        ? null
                        : _togglePlayback,
                    icon: Icon(
                      state.data?.playing == true
                          ? Icons.pause
                          : Icons.play_arrow,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StreamBuilder<Duration>(
                      stream: _player.positionStream,
                      builder: (context, position) {
                        final duration =
                            _duration ?? _player.duration ?? Duration.zero;
                        final maxMillis = duration.inMilliseconds.toDouble();
                        final currentMillis =
                            (_dragPosition ??
                                    (position.data ?? Duration.zero)
                                        .inMilliseconds
                                        .toDouble())
                                .clamp(0.0, maxMillis);
                        return Row(
                          children: [
                            Text(
                              displayDuration(
                                Duration(milliseconds: currentMillis.round()),
                              ),
                              textDirection: TextDirection.ltr,
                            ),
                            Expanded(
                              child: Slider(
                                value: currentMillis,
                                max: maxMillis > 0 ? maxMillis : 1,
                                onChanged: _loading || maxMillis <= 0
                                    ? null
                                    : (value) =>
                                          setState(() => _dragPosition = value),
                                onChangeEnd: (value) async {
                                  try {
                                    await widget.authorize?.call();
                                    if (!mounted) return;
                                    await _player.seek(
                                      Duration(milliseconds: value.round()),
                                    );
                                  } catch (error) {
                                    if (mounted) {
                                      setState(
                                        () => _error =
                                            'לא ניתן לעבור למיקום המבוקש: $error',
                                      );
                                    }
                                  } finally {
                                    if (mounted) {
                                      setState(() => _dragPosition = null);
                                    }
                                  }
                                },
                              ),
                            ),
                            Text(
                              duration > Duration.zero
                                  ? displayDuration(duration)
                                  : '--:--',
                              textDirection: TextDirection.ltr,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<double>(
                    value: _speed,
                    hint: const Text('מהירות'),
                    items: const [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text('×$value'),
                          ),
                        )
                        .toList(),
                    onChanged: _loading
                        ? null
                        : (value) async {
                            if (value == null) return;
                            try {
                              await _player.setSpeed(value);
                              if (mounted) setState(() => _speed = value);
                            } catch (error) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'לא ניתן לשנות מהירות: $error',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
