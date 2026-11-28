import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Only the administration entry point may initialize a new administrator
/// password. An existing password is required in either entry point.
final adminLaunchProvider = Provider<bool>((ref) => false);

/// A moderator session grants access to the waiting room, never to settings.
final moderatorSessionProvider = StateProvider<bool>((ref) => false);
