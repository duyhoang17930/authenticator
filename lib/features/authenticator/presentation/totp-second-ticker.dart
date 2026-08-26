import 'dart:async';

import 'package:flutter/foundation.dart';

class TotpSecondTicker extends ChangeNotifier {
  TotpSecondTicker() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => notifyListeners());
  }

  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
