import 'dart:math';

import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/widgets/app_primary_button.dart';
import 'package:authenticator/core/widgets/security_illustration.dart';
import 'package:flutter/material.dart';

class AuthenticatorEmptyPlaceholder extends StatelessWidget {
  const AuthenticatorEmptyPlaceholder({required this.onAddAccount, super.key});

  final VoidCallback onAddAccount;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 72),
        Center(
          child: SecurityIllustration(size: min(screenWidth * 0.78, 320)),
        ),
        const SizedBox(height: 28),
        Text(
          'Add your first\naccount',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: 320,
          child: Text(
            'Protect your accounts with two-step verification.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: 40),
        AppPrimaryButton(
          label: 'Add new',
          leadingIcon: Icons.add_rounded,
          onPressed: onAddAccount,
        ),
      ],
    );
  }
}
