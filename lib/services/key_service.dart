import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/constants/app_constants.dart';

class KeyMissingException implements Exception {}

/// Database key: random, created on this phone, wrapped by Android Keystore.
class KeyService {
  // resetOnError would silently throw away the key, and the data with it.
  static const _store =
      FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: false));

  Future<String> databaseKey({required bool databaseExists}) async {
    final saved = await _store.read(key: AppConstants.dbKeyName);
    if (saved != null) return saved;
    if (databaseExists) throw KeyMissingException();
    final r = Random.secure();
    final key = [
      for (var i = 0; i < AppConstants.dbKeyBytes; i++)
        r.nextInt(256).toRadixString(16).padLeft(2, '0')
    ].join();
    await _store.write(key: AppConstants.dbKeyName, value: key);
    return key;
  }
}
