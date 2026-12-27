import 'package:local_auth/local_auth.dart';

import '../core/constants/app_strings.dart';

/// Fingerprint, face, or the phone's own PIN.
class LockService {
  final _auth = LocalAuthentication();

  Future<bool> available() => _auth.isDeviceSupported();

  Future<bool> unlock() async {
    try {
      return await _auth.authenticate(
        localizedReason: AppStrings.unlockReason,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException {
      return false;
    }
  }
}
