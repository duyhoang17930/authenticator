import 'package:authenticator/features/onboarding/presentation/face-id-setup-screen.dart';
import 'package:authenticator/features/onboarding/presentation/onboarding-intro-screen.dart';
import 'package:authenticator/features/onboarding/presentation/pin-setup-screen.dart';
import 'package:authenticator/features/onboarding/presentation/widgets/cloud-protection-illustration.dart';
import 'package:authenticator/features/onboarding/presentation/widgets/onboarding-demo-card-stack.dart';
import 'package:flutter/material.dart';

typedef OnboardingFinishedCallback =
    Future<void> Function(String? pin, bool biometricsEnabled);

class OnboardingFlowScreen extends StatefulWidget {
  const OnboardingFlowScreen({required this.onFinished, super.key});

  final OnboardingFinishedCallback onFinished;

  @override
  State<OnboardingFlowScreen> createState() => _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends State<OnboardingFlowScreen> {
  OnboardingStage _stage = OnboardingStage.welcome;
  String? _createdPin;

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
          onCompleted: (pin) {
            _createdPin = pin;
            _goTo(OnboardingStage.biometric);
          },
        ),
        OnboardingStage.biometric => FaceIdSetupScreen(
          key: const ValueKey(OnboardingStage.biometric),
          onSkip: () => widget.onFinished(_createdPin, false),
          onContinue: (enabled) => widget.onFinished(_createdPin, enabled),
        ),
      },
    );
  }
}

enum OnboardingStage { welcome, protection, pin, biometric }
