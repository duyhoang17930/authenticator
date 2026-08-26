import 'dart:math';
import 'dart:typed_data';

import 'package:authenticator/data/models/totp-algorithm.dart';
import 'package:authenticator/services/base32-service.dart';
import 'package:cryptography/cryptography.dart';

class TotpService {
  TotpService({
    Base32Service? base32Service,
    DateTime Function()? now,
  }) : _base32Service = base32Service ?? Base32Service(),
       _now = now ?? DateTime.now;

  final Base32Service _base32Service;
  final DateTime Function() _now;

  Future<String> generateCode({
    required String secret,
    TotpAlgorithm algorithm = TotpAlgorithm.sha1,
    int digits = 6,
    int period = 30,
    DateTime? timestamp,
  }) async {
    final secretBytes = Uint8List.fromList(_base32Service.decode(secret));
    final counter = timeCounter(period: period, timestamp: timestamp);
    final counterBytes = _counterBytes(counter);
    final mac = await algorithm.macAlgorithm.calculateMac(
      counterBytes,
      secretKey: SecretKey(secretBytes),
    );

    final hash = await mac.bytes;
    final offset = hash.last & 0x0F;
    final binary =
        ((hash[offset] & 0x7F) << 24) |
        ((hash[offset + 1] & 0xFF) << 16) |
        ((hash[offset + 2] & 0xFF) << 8) |
        (hash[offset + 3] & 0xFF);
    final otp = binary % pow(10, digits).toInt();
    return otp.toString().padLeft(digits, '0');
  }

  int timeCounter({int period = 30, DateTime? timestamp}) {
    final instant = timestamp ?? _now();
    return instant.millisecondsSinceEpoch ~/ 1000 ~/ period;
  }

  int remainingSeconds({int period = 30, DateTime? timestamp}) {
    final instant = timestamp ?? _now();
    final elapsed = instant.millisecondsSinceEpoch ~/ 1000 % period;
    return period - elapsed;
  }

  String formatCode(String code) {
    if (code.length == 6) {
      return '${code.substring(0, 3)} ${code.substring(3)}';
    }
    if (code.length == 8) {
      return '${code.substring(0, 4)} ${code.substring(4)}';
    }
    return code;
  }

  Uint8List _counterBytes(int counter) {
    final bytes = Uint8List(8);
    for (var index = 7; index >= 0; index--) {
      bytes[index] = counter & 0xFF;
      counter >>= 8;
    }
    return bytes;
  }
}
