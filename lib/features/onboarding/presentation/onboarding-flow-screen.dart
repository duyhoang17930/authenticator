import 'package:authenticator/features/home/presentation/home_shell.dart';
import 'package:authenticator/features/onboarding/presentation/face-id-setup-screen.dart';
import 'package:authenticator/features/onboarding/presentation/onboarding-intro-screen.dart';
import 'package:authenticator/features/onboarding/presentation/pin-setup-screen.dart';
import 'package:authenticator/features/onboarding/presentation/widgets/cloud-protection-illustration.dart';
import 'package:authenticator/features/onboarding/presentation/widgets/onboarding-demo-card-stack.dart';
import 'package:flutter/material.dart';

class OnboardingFlowScreen extends StatefulWidget {
  const OnboardingFlowScreen({super.key});

  @override
  State<OnboardingFlowScreen> createState() => _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends State<OnboardingFlowScreen> {
  OnboardingStage _stage = OnboardingStage.welcome;

  void _goTo(OnboardingStage stage) {
    setState(() => _stage = stage);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        final offset = Tween<Offset>(
          begin: const Offset(0.05, 0),
          end: Offset.zero,
        ).animate(animation);

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offset, child: child),
        );
      },
      child: switch (_stage) {
        OnboardingStage.welcome => OnboardingIntroScreen(
          key: const ValueKey(OnboardingStage.welcome),
          illustration: const OnboardingDemoCardStack(),
          title: 'Authenticator app',
          subtitle:
              'Powerful security for your accounts with two-factor authentication.',
          buttonLabel: 'Continue',
          onPressed: () => _goTo(OnboardingStage.protection),
        ),
        OnboardingStage.protection => OnboardingIntroScreen(
          key: const ValueKey(OnboardingStage.protection),
          illustration: const CloudProtectionIllustration(),
          title: 'Protect every account',
          subtitle:
              'Protect Login.gov, Microsoft, Google, Facebook and many other services.',
          buttonLabel: 'Continue',
          onPressed: () => _goTo(OnboardingStage.pin),
        ),
        OnboardingStage.pin => PinSetupScreen(
          key: const ValueKey(OnboardingStage.pin),
          onSkip: () => _goTo(OnboardingStage.biometric),
          onCompleted: () => _goTo(OnboardingStage.biometric),
        ),
        OnboardingStage.biometric => FaceIdSetupScreen(
          key: const ValueKey(OnboardingStage.biometric),
          onSkip: _finish,
          onContinue: _finish,
        ),
      },
    );
  }

  void _finish() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeShell(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }
}

enum OnboardingStage { welcome, protection, pin, biometric }
