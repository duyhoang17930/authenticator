import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pbkdf2 benchmark', () async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 120000,
      bits: 256,
    );
    final stopwatch = Stopwatch()..start();
    await pbkdf2.deriveKeyFromPassword(password: '123456', nonce: [1,2,3,4,5,6,7,8,9,0,1,2,3,4,5,6]);
    print('Time taken: ${stopwatch.elapsedMilliseconds}ms');
  });
}
