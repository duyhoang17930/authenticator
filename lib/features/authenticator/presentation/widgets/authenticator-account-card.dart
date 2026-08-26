import 'dart:async';

import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/services/totp-service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AuthenticatorAccountCard extends StatefulWidget {
  const AuthenticatorAccountCard({required this.account, super.key});

  final AuthenticatorAccountDraft account;

  @override
  State<AuthenticatorAccountCard> createState() => _AuthenticatorAccountCardState();
}

class _AuthenticatorAccountCardState extends State<AuthenticatorAccountCard> {
  final TotpService _totpService = TotpService();
  Timer? _timer;
  String _code = '••• •••';
  int _remainingSeconds = 30;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _ProviderAvatar(label: widget.account.issuer),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.account.issuer,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (widget.account.accountName.isNotEmpty)
                      Text(
                        widget.account.accountName,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  _code,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.bluePrimary,
                    fontSize: 30,
                    letterSpacing: 3,
                  ),
                ),
              ),
              IconButton(
                onPressed: _copyCode,
                icon: const Icon(
                  Icons.copy_rounded,
                  color: AppColors.bluePrimary,
                ),
              ),
              _CountdownBadge(seconds: _remainingSeconds),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _refresh() async {
    final code = await _totpService.generateCode(
      secret: widget.account.secret,
      algorithm: widget.account.algorithm,
      digits: widget.account.digits,
      period: widget.account.period,
    );
    if (!mounted) return;

    setState(() {
      _code = _totpService.formatCode(code);
      _remainingSeconds = _totpService.remainingSeconds(period: widget.account.period);
    });
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: _code.replaceAll(' ', '')));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Code copied.')),
    );
  }
}

class _CountdownBadge extends StatelessWidget {
  const _CountdownBadge({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.green, width: 3),
      ),
      child: Text(
        '$seconds',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.green,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _ProviderAvatar extends StatelessWidget {
  const _ProviderAvatar({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.bluePrimary,
        shape: BoxShape.circle,
      ),
      child: Text(
        label.isEmpty ? '?' : label.characters.first.toUpperCase(),
        style: const TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
