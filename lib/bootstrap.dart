import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/security/pin-verifier-service.dart';
import 'package:authenticator/core/security/secure-storage-service.dart';
import 'package:authenticator/core/widgets/security_illustration.dart';
import 'package:authenticator/features/app-lock/presentation/app-lock-screen.dart';
import 'package:authenticator/features/home/presentation/home_shell.dart';
import 'package:authenticator/features/onboarding/data/onboarding-local-store.dart';
import 'package:authenticator/features/onboarding/presentation/onboarding-flow-screen.dart';
import 'package:flutter/material.dart';

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  final OnboardingLocalStore _onboardingStore = OnboardingLocalStore();
  final PinVerifierService _pinVerifierService = PinVerifierService(
    const FlutterSecureStorageService(),
  );

  late Future<_BootstrapState> _bootstrapFuture;

  @override
  void initState() {
    super.initState();
    _bootstrapFuture = _loadBootstrapState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_BootstrapState>(
      future: _bootstrapFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _BootstrapLoadingScreen();
        }

        return switch (snapshot.data ?? _BootstrapState.loading) {
          _BootstrapState.home => const HomeShell(),
          _BootstrapState.locked => AppLockScreen(
            pinVerifierService: _pinVerifierService,
            onUnlocked: _unlock,
          ),
          _BootstrapState.onboarding => OnboardingFlowScreen(
            onFinished: _completeOnboarding,
          ),
          _BootstrapState.loading => const _BootstrapLoadingScreen(),
        };
      },
    );
  }

  Future<void> _completeOnboarding(String? pin, bool biometricsEnabled) async {
    if (pin != null && pin.isNotEmpty) {
      await _pinVerifierService.savePin(pin);
    }

    await _onboardingStore.setBiometricsEnabled(biometricsEnabled);
    await _onboardingStore.setOnboardingCompleted(true);

    if (!mounted) return;
    setState(() {
      _bootstrapFuture = Future<_BootstrapState>.value(
        pin != null && pin.isNotEmpty
            ? _BootstrapState.locked
            : _BootstrapState.home,
      );
    });
  }

  Future<_BootstrapState> _loadBootstrapState() async {
    final isOnboardingCompleted = await _onboardingStore
        .isOnboardingCompleted();
    if (!isOnboardingCompleted) {
      return _BootstrapState.onboarding;
    }

    final hasPin = await _pinVerifierService.hasPin();
    if (hasPin) {
      return _BootstrapState.locked;
    }

    return _BootstrapState.home;
  }

  void _unlock() {
    setState(() {
      _bootstrapFuture = Future<_BootstrapState>.value(_BootstrapState.home);
    });
  }
}

enum _BootstrapState { loading, onboarding, locked, home }

class _BootstrapLoadingScreen extends StatelessWidget {
  const _BootstrapLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SecurityIllustration(size: 160),
              SizedBox(height: 24),
              CircularProgressIndicator.adaptive(),
            ],
          ),
        ),
      ),
    );
  }
}
