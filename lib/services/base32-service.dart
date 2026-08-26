class Base32Service {
  static const _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

  List<int> decode(String input) {
    final normalized = _normalize(input);
    if (normalized.isEmpty) {
      throw const FormatException('Base32 secret is empty.');
    }

    var buffer = 0;
    var bitsLeft = 0;
    final output = <int>[];

    for (final rune in normalized.runes) {
      final char = String.fromCharCode(rune);
      final value = _alphabet.indexOf(char);
      if (value == -1) {
        throw FormatException('Invalid Base32 character: $char');
      }

      buffer = (buffer << 5) | value;
      bitsLeft += 5;

      while (bitsLeft >= 8) {
        bitsLeft -= 8;
        output.add((buffer >> bitsLeft) & 0xFF);
      }
    }

    return output;
  }

  bool isValid(String input) {
    try {
      decode(input);
      return true;
    } on FormatException {
      return false;
    }
  }

  String normalize(String input) => _normalize(input);

  String _normalize(String input) {
    return input.replaceAll(RegExp(r'\s+'), '').replaceAll('=', '').toUpperCase();
  }
}
