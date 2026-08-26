import 'dart:async';

import 'package:flutter/services.dart';

enum ClipboardClearSlot { otp, password }

class ClipboardSecurityService {
  ClipboardSecurityService._();

  static final ClipboardSecurityService instance = ClipboardSecurityService._();

  final Map<ClipboardClearSlot, Timer> _timers = {};

  Future<void> copyText(
    String value, {
    required ClipboardClearSlot slot,
    required Duration clearAfter,
  }) async {
    await Clipboard.setData(ClipboardData(text: value));
    _scheduleClear(value, slot: slot, clearAfter: clearAfter);
  }

  void _scheduleClear(
    String value, {
    required ClipboardClearSlot slot,
    required Duration clearAfter,
  }) {
    _timers.remove(slot)?.cancel();
    if (clearAfter <= Duration.zero) return;

    late final Timer timer;
    timer = Timer(clearAfter, () async {
      if (_timers[slot] != timer) return;

      final currentData = await Clipboard.getData(Clipboard.kTextPlain);
      if (_timers[slot] != timer) return;

      if (currentData?.text == value) {
        await Clipboard.setData(const ClipboardData(text: ''));
      }

      if (_timers[slot] == timer) {
        _timers.remove(slot);
      }
    });

    _timers[slot] = timer;
  }
}
