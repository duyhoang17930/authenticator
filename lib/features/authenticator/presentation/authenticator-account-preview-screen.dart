import 'dart:async';

import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/widgets/app_primary_button.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/services/totp-service.dart';
import 'package:flutter/material.dart';

class AuthenticatorAccountPreviewScreen extends StatefulWidget {
  const AuthenticatorAccountPreviewScreen({
    required this.draft,
    this.saveLabel = 'Save account',
    super.key,
  });

  final AuthenticatorAccountDraft draft;
  final String saveLabel;

  @override
  State<AuthenticatorAccountPreviewScreen> createState() =>
      _AuthenticatorAccountPreviewScreenState();
}

class _AuthenticatorAccountPreviewScreenState
    extends State<AuthenticatorAccountPreviewScreen> {
  final TotpService _totpService = TotpService();
  Timer? _timer;
  String _code = '••• •••';
  int _remainingSeconds = 30;

  @override
  void initState() {
    super.initState();
    _refreshCode();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _refreshCode());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: const Text('Review account'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: context.appThemeColors.surface,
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.draft.issuer,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        if (widget.draft.accountName.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            widget.draft.accountName,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          _code,
                          style: Theme.of(context).textTheme.displayLarge
                              ?.copyWith(
                                color: AppColors.bluePrimary,
                                letterSpacing: 3,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Refreshes in $_remainingSeconds seconds',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          '${widget.draft.algorithm.label} · ${widget.draft.digits} digits · ${widget.draft.period}s',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  AppPrimaryButton(
                    label: widget.saveLabel,
                    trailingIcon: Icons.check_rounded,
                    onPressed: () => Navigator.of(context).pop(widget.draft),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _refreshCode() async {
    final code = await _totpService.generateCode(
      secret: widget.draft.secret,
      algorithm: widget.draft.algorithm,
      digits: widget.draft.digits,
      period: widget.draft.period,
    );
    if (!mounted) return;

    setState(() {
      _code = _totpService.formatCode(code);
      _remainingSeconds = _totpService.remainingSeconds(
        period: widget.draft.period,
      );
    });
  }
}
