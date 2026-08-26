import 'package:authenticator/core/theme/app_theme.dart';
import 'package:authenticator/features/onboarding/presentation/onboarding-flow-screen.dart';
import 'package:flutter/material.dart';

class AuthenticatorApp extends StatelessWidget {
  const AuthenticatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Authenticator',
      theme: AppTheme.light(),
      home: const OnboardingFlowScreen(),
    );
  }
}
