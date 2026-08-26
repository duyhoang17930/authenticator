import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/data/models/totp-algorithm.dart';
import 'package:authenticator/services/base32-service.dart';

class OtpAuthParser {
  OtpAuthParser({Base32Service? base32Service})
    : _base32Service = base32Service ?? Base32Service();

  final Base32Service _base32Service;

  AuthenticatorAccountDraft parse(String value) {
    final uri = Uri.parse(value.trim());
    if (uri.scheme != 'otpauth') {
      throw const FormatException('Unsupported URI scheme.');
    }
    if (uri.host.toLowerCase() != 'totp') {
      throw const FormatException('Only TOTP URIs are supported.');
    }

    final label = Uri.decodeComponent(uri.path.replaceFirst('/', '')).trim();
    if (label.isEmpty) {
      throw const FormatException('Account label is missing.');
    }

    final secret = uri.queryParameters['secret'];
    if (secret == null || secret.trim().isEmpty) {
      throw const FormatException('Secret is missing.');
    }

    final issuerFromLabel = _issuerFromLabel(label);
    final accountName = _accountFromLabel(label);
    final issuer = (uri.queryParameters['issuer'] ?? issuerFromLabel).trim();
    final algorithmValue = uri.queryParameters['algorithm'] ?? 'SHA1';
    final digits = int.tryParse(uri.queryParameters['digits'] ?? '6') ?? 6;
    final period = int.tryParse(uri.queryParameters['period'] ?? '30') ?? 30;
    final normalizedSecret = _base32Service.normalize(secret);

    if (!_base32Service.isValid(normalizedSecret)) {
      throw const FormatException('Secret is not valid Base32.');
    }
    if (issuer.isEmpty) {
      throw const FormatException('Issuer is missing.');
    }
    if (digits <= 0 || period <= 0) {
      throw const FormatException('Digits and period must be positive.');
    }

    return AuthenticatorAccountDraft(
      issuer: issuer,
      accountName: accountName,
      secret: normalizedSecret,
      algorithm: TotpAlgorithm.fromString(algorithmValue),
      digits: digits,
      period: period,
      iconKey: normalizeAuthenticatorIconKey(issuer),
    );
  }

  String _issuerFromLabel(String label) {
    final segments = label.split(':');
    return segments.length > 1 ? segments.first.trim() : '';
  }

  String _accountFromLabel(String label) {
    final segments = label.split(':');
    return segments.length > 1 ? segments.sublist(1).join(':').trim() : label;
  }
}
