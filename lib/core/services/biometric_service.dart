import 'package:local_auth/local_auth.dart';

abstract interface class BiometricPlatform {
  Future<List<BiometricType>> getAvailableBiometrics();

  Future<bool> authenticate({
    required String localizedReason,
    required bool biometricOnly,
    required bool persistAcrossBackgrounding,
  });
}

class _LocalAuthBiometricPlatform implements BiometricPlatform {
  final LocalAuthentication _auth = LocalAuthentication();

  @override
  Future<List<BiometricType>> getAvailableBiometrics() {
    return _auth.getAvailableBiometrics();
  }

  @override
  Future<bool> authenticate({
    required String localizedReason,
    required bool biometricOnly,
    required bool persistAcrossBackgrounding,
  }) {
    return _auth.authenticate(
      localizedReason: localizedReason,
      biometricOnly: biometricOnly,
      persistAcrossBackgrounding: persistAcrossBackgrounding,
    );
  }
}

class BiometricService {
  BiometricService({BiometricPlatform? platform})
    : _platform = platform ?? _LocalAuthBiometricPlatform();

  final BiometricPlatform _platform;

  Future<bool> hasEnrolledBiometrics() async {
    try {
      final biometrics = await _platform.getAvailableBiometrics();
      return biometrics.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate({
    String reason = 'Por favor, autentique-se para continuar',
  }) => _authenticate(reason, biometricOnly: true);

  Future<bool> authenticateDevice({
    required String reason,
    bool persistAcrossBackgrounding = true,
  }) => _authenticate(
    reason,
    biometricOnly: false,
    persistAcrossBackgrounding: persistAcrossBackgrounding,
  );

  Future<bool> _authenticate(
    String reason, {
    required bool biometricOnly,
    bool persistAcrossBackgrounding = true,
  }) async {
    try {
      return await _platform.authenticate(
        localizedReason: reason,
        biometricOnly: biometricOnly,
        persistAcrossBackgrounding: persistAcrossBackgrounding,
      );
    } catch (_) {
      return false;
    }
  }
}
