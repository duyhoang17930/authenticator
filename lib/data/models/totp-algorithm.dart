import 'package:cryptography/cryptography.dart';

enum TotpAlgorithm {
  sha1,
  sha256,
  sha512;

  String get label => switch (this) {
    TotpAlgorithm.sha1 => 'SHA1',
    TotpAlgorithm.sha256 => 'SHA256',
    TotpAlgorithm.sha512 => 'SHA512',
  };

  MacAlgorithm get macAlgorithm => switch (this) {
    TotpAlgorithm.sha1 => Hmac.sha1(),
    TotpAlgorithm.sha256 => Hmac.sha256(),
    TotpAlgorithm.sha512 => Hmac.sha512(),
  };

  static TotpAlgorithm fromString(String value) {
    return switch (value.trim().toUpperCase()) {
      'SHA1' => TotpAlgorithm.sha1,
      'SHA256' => TotpAlgorithm.sha256,
      'SHA512' => TotpAlgorithm.sha512,
      _ => throw FormatException('Unsupported TOTP algorithm: $value'),
    };
  }
}
