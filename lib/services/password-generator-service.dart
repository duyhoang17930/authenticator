import 'dart:math';

class PasswordGeneratorOptions {
  const PasswordGeneratorOptions({
    this.length = 20,
    this.useUppercase = true,
    this.useLowercase = true,
    this.useNumbers = true,
    this.useSymbols = true,
    this.avoidAmbiguous = false,
  });

  final int length;
  final bool useUppercase;
  final bool useLowercase;
  final bool useNumbers;
  final bool useSymbols;
  final bool avoidAmbiguous;

  PasswordGeneratorOptions copyWith({
    int? length,
    bool? useUppercase,
    bool? useLowercase,
    bool? useNumbers,
    bool? useSymbols,
    bool? avoidAmbiguous,
  }) {
    return PasswordGeneratorOptions(
      length: length ?? this.length,
      useUppercase: useUppercase ?? this.useUppercase,
      useLowercase: useLowercase ?? this.useLowercase,
      useNumbers: useNumbers ?? this.useNumbers,
      useSymbols: useSymbols ?? this.useSymbols,
      avoidAmbiguous: avoidAmbiguous ?? this.avoidAmbiguous,
    );
  }
}

class PasswordGeneratorService {
  PasswordGeneratorService() : _random = Random.secure();

  final Random _random;

  String generate(PasswordGeneratorOptions options) {
    final pools = <String>[];
    if (options.useUppercase) pools.add(_filter('ABCDEFGHJKLMNPQRSTUVWXYZ', options));
    if (options.useLowercase) pools.add(_filter('abcdefghijkmnopqrstuvwxyz', options));
    if (options.useNumbers) pools.add(_filter('23456789', options));
    if (options.useSymbols) pools.add(_filter('@#%&*+-_=!?~^', options));

    if (pools.isEmpty) {
      throw StateError('At least one character set must be enabled.');
    }

    final mergedPool = pools.join();
    final characters = <String>[
      for (final pool in pools) _pick(pool),
    ];

    while (characters.length < options.length) {
      characters.add(_pick(mergedPool));
    }

    return _shuffle(characters).join();
  }

  String _filter(String value, PasswordGeneratorOptions options) {
    if (!options.avoidAmbiguous) return value;
    return value.replaceAll(RegExp(r'[IlO0o1|]'), '');
  }

  String _pick(String pool) {
    return pool[_random.nextInt(pool.length)];
  }

  List<String> _shuffle(List<String> values) {
    final shuffled = List<String>.from(values);
    for (var index = shuffled.length - 1; index > 0; index--) {
      final swapIndex = _random.nextInt(index + 1);
      final current = shuffled[index];
      shuffled[index] = shuffled[swapIndex];
      shuffled[swapIndex] = current;
    }
    return shuffled;
  }
}
