import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/constants/app_constants.dart';

/// Remembers what was bought, for when Google Play cannot be asked. Kept
/// outside the database, so a shared backup never carries it along.
class ProMemory {
  const ProMemory();
  static const _box = FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: false));

  Future<String?> read() => _box.read(key: AppConstants.proKeyName);
  Future<void> write(String? v) => v == null
      ? _box.delete(key: AppConstants.proKeyName)
      : _box.write(key: AppConstants.proKeyName, value: v);
}
