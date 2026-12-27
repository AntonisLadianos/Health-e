import 'dart:convert';

import 'package:app/core/security/password_hasher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('matches a known PBKDF2-HMAC-SHA256 test vector', () {
    final key = PasswordHasher.pbkdf2('password', utf8.encode('salt'), 4096);
    final hex = key.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

    expect(
      hex,
      'c5e478d59288c841aa530db6845c4c8d962893a001ce4e11a4963873aa98134a',
    );
  });

  test('accepts the right password and rejects a wrong one', () async {
    final stored = await PasswordHasher.hash('correct horse');

    expect(await PasswordHasher.verify('correct horse', stored), isTrue);
    expect(await PasswordHasher.verify('wrong horse', stored), isFalse);
  });

  test('never stores the password and salts each hash', () async {
    final first = await PasswordHasher.hash('same password');
    final second = await PasswordHasher.hash('same password');

    expect(first, isNot(contains('same password')));
    expect(first, isNot(second));
  });

  test('rejects a stored value that is not a hash', () async {
    expect(await PasswordHasher.verify('plain', 'plain'), isFalse);
  });
}
