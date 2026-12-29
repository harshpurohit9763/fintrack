import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../core/constants/app_constants.dart';
import '../data/repository.dart';

class BackupException implements Exception {}

/// Backup file: magic, 16-byte salt, 12-byte nonce, AES-256-GCM data, 16-byte tag.
class BackupService {
  BackupService(this.repo);
  final Repository repo;

  static final _magic = ascii.encode(AppConstants.backupMagic);

  Future<Uint8List> export(String passphrase) async {
    final data = jsonEncode({'schema': repo.db.schemaVersion, 'tables': await repo.dump()});
    return Isolate.run(() => seal(data, passphrase));
  }

  Future<void> import(Uint8List file, String passphrase) async {
    final Map<String, dynamic> json;
    try {
      json = jsonDecode(await Isolate.run(() => open(file, passphrase))) as Map<String, dynamic>;
      final schema = json['schema'] as int;
      if (schema < 1 || schema > repo.db.schemaVersion) throw BackupException();
    } catch (_) {
      throw BackupException();
    }
    await repo.restore(json['tables'] as Map<String, dynamic>, schema: json['schema'] as int);
  }

  Future<Uint8List> sealText(String text, String pass) => Isolate.run(() => seal(text, pass));
  Future<String> openText(Uint8List file, String pass) => Isolate.run(() => open(file, pass));

  static Future<SecretKey> _key(String pass, List<int> salt) => Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: AppConstants.backupIterations,
        bits: 256,
      ).deriveKeyFromPassword(password: pass, nonce: salt);

  static Future<Uint8List> seal(String text, String pass) async {
    final r = Random.secure();
    final salt = List.generate(16, (_) => r.nextInt(256));
    final box = await AesGcm.with256bits()
        .encrypt(utf8.encode(text), secretKey: await _key(pass, salt));
    return Uint8List.fromList([..._magic, ...salt, ...box.concatenation()]);
  }

  static Future<String> open(Uint8List f, String pass) async {
    final head = _magic.length;
    if (f.length < head + 44 || ascii.decode(f.sublist(0, head), allowInvalid: true) != AppConstants.backupMagic) {
      throw BackupException();
    }
    final box = SecretBox.fromConcatenation(f.sublist(head + 16), nonceLength: 12, macLength: 16);
    return utf8.decode(await AesGcm.with256bits()
        .decrypt(box, secretKey: await _key(pass, f.sublist(head, head + 16))));
  }
}
