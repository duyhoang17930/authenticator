import 'dart:async';

import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/features/authenticator/presentation/totp-second-ticker.dart';
import 'package:authenticator/services/totp-service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum _AccountMenuAction { edit, delete }

class AuthenticatorAccountCard extends StatefulWidget {
  const AuthenticatorAccountCard({
    required this.account,
    required this.ticker,
    this.onEdit,
    this.onDelete,
    super.key,
  });

  final AuthenticatorAccountDraft account;
  final TotpSecondTicker ticker;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  State<AuthenticatorAccountCard> createState() =>
      _AuthenticatorAccountCardState();
}

class _AuthenticatorAccountCardState extends State<AuthenticatorAccountCard> {
  final TotpService _totpService = TotpService();
  String _code = '••• •••';
  int _remainingSeconds = 30;
  bool _isRefreshing = false;

  bool get _showsMenu => widget.onEdit != null || widget.onDelete != null;

  @override
  void initState() {
    super.initState();
    widget.ticker.addListener(_refresh);
    _refresh();
  }

  @override
  void didUpdateWidget(covariant AuthenticatorAccountCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ticker != widget.ticker) {
      oldWidget.ticker.removeListener(_refresh);
      widget.ticker.addListener(_refresh);
    }
    if (oldWidget.account != widget.account) {
      _refresh();
    }
  }

  @override
  void dispose() {
    widget.ticker.removeListener(_refresh);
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
            crossAxisAlignment: CrossAxisAlignment.start,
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
              if (_showsMenu)
                PopupMenuButton<_AccountMenuAction>(
                  onSelected: _handleMenuAction,
                  itemBuilder: (context) {
                    return [
                      if (widget.onEdit != null)
                        const PopupMenuItem(
                          value: _AccountMenuAction.edit,
                          child: Text('Edit'),
                        ),
                      if (widget.onDelete != null)
                        const PopupMenuItem(
                          value: _AccountMenuAction.delete,
                          child: Text('Delete'),
                        ),
                    ];
                  },
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: AppColors.textSecondary,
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

  void _handleMenuAction(_AccountMenuAction action) {
    switch (action) {
      case _AccountMenuAction.edit:
        widget.onEdit?.call();
        return;
      case _AccountMenuAction.delete:
        widget.onDelete?.call();
        return;
    }
  }

  Future<void> _refresh() async {
    if (_isRefreshing) return;
    _isRefreshing = true;

    try {
      final code = await _totpService.generateCode(
        secret: widget.account.secret,
        algorithm: widget.account.algorithm,
        digits: widget.account.digits,
        period: widget.account.period,
      );
      if (!mounted) return;

      setState(() {
        _code = _totpService.formatCode(code);
        _remainingSeconds = _totpService.remainingSeconds(
          period: widget.account.period,
        );
      });
    } finally {
      _isRefreshing = false;
    }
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
