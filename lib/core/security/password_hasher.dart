import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Hashes passwords with PBKDF2-HMAC-SHA256 and a random salt per password.
///
/// Stored format: `pbkdf2_sha256$<iterations>$<salt>$<hash>` (base64).
class PasswordHasher {
  static const String _prefix = 'pbkdf2_sha256';
  static const int _iterations = 100000;
  static const int _saltLength = 16;

  static Future<String> hash(String password) async {
    final random = Random.secure();
    final salt = Uint8List.fromList(
      List.generate(_saltLength, (_) => random.nextInt(256)),
    );
    final key = await _derive(password, salt, _iterations);
    return '$_prefix\$$_iterations\$${base64Encode(salt)}\$${base64Encode(key)}';
  }

  static Future<bool> verify(String password, String stored) async {
    final parts = stored.split(r'$');
    if (parts.length != 4 || parts[0] != _prefix) return false;
    final iterations = int.tryParse(parts[1]);
    if (iterations == null || iterations < 1) return false;

    final expected = base64Decode(parts[3]);
    final actual = await _derive(password, base64Decode(parts[2]), iterations);
    if (actual.length != expected.length) return false;

    // Compare every byte, so timing does not reveal where they differ.
    var difference = 0;
    for (var i = 0; i < actual.length; i++) {
      difference |= actual[i] ^ expected[i];
    }
    return difference == 0;
  }

  /// Runs in a separate isolate to keep the UI responsive.
  static Future<Uint8List> _derive(
    String password,
    Uint8List salt,
    int iterations,
  ) => Isolate.run(() => pbkdf2(password, salt, iterations));

  /// First PBKDF2 block, which is all a 32-byte key needs.
  static Uint8List pbkdf2(String password, List<int> salt, int iterations) {
    final hmac = Hmac(sha256, utf8.encode(password));
    var block = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
    final result = Uint8List.fromList(block);
    for (var i = 1; i < iterations; i++) {
      block = hmac.convert(block).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= block[j];
      }
    }
    return result;
  }
}
