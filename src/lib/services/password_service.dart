import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

/// Password records are versioned and independently salted. Work runs away
/// from Flutter's UI isolate, including on lower-power kiosk machines.
class PasswordService {
  final int iterations;
  const PasswordService({this.iterations = 600000});

  static String? validateNewPassword(String value) {
    if (value.length < 8) return 'יש לבחור סיסמה בת 8 תווים לפחות.';
    if (value.length > 1024) return 'הסיסמה ארוכה מדי.';
    return null;
  }

  Future<String> hash(String password) async {
    final error = validateNewPassword(password);
    if (error != null) throw ArgumentError(error);
    if (iterations < 10000 || iterations > 1000000) {
      throw ArgumentError('Unsupported PBKDF2 work factor');
    }
    final rounds = iterations;
    return Isolate.run(() async {
      final random = Random.secure();
      final salt = List<int>.generate(16, (_) => random.nextInt(256));
      final algorithm = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: rounds,
        bits: 256,
      );
      final key = await algorithm.deriveKeyFromPassword(
        password: password,
        nonce: salt,
      );
      return 'pbkdf2-sha256\$$rounds\$${base64Encode(salt)}\$${base64Encode(await key.extractBytes())}';
    });
  }

  Future<bool> verify(String password, String? record) async {
    if (record == null || password.length > 1024 || record.length > 256) {
      return false;
    }
    final parts = record.split(r'$');
    if (parts.length != 4 || parts[0] != 'pbkdf2-sha256') return false;
    final rounds = int.tryParse(parts[1]);
    if (rounds == null || rounds < 10000 || rounds > 1000000) return false;
    try {
      final salt = base64Decode(parts[2]);
      final expected = base64Decode(parts[3]);
      if (salt.length != 16 || expected.length != 32) return false;
      return await Isolate.run(() async {
        final algorithm = Pbkdf2(
          macAlgorithm: Hmac.sha256(),
          iterations: rounds,
          bits: 256,
        );
        final key = await algorithm.deriveKeyFromPassword(
          password: password,
          nonce: salt,
        );
        final actual = await key.extractBytes();
        var difference = actual.length ^ expected.length;
        for (var i = 0; i < expected.length; i++) {
          difference |= actual[i] ^ expected[i];
        }
        return difference == 0;
      });
    } on FormatException {
      return false;
    }
  }
}
