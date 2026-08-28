import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/security/biometric-auth-service.dart';
import 'package:authenticator/core/security/pin-verifier-service.dart';
import 'package:authenticator/core/security/secure-storage-service.dart';
import 'package:authenticator/core/widgets/security_illustration.dart';
import 'package:authenticator/features/app-lock/presentation/app-lock-screen.dart';
import 'package:authenticator/features/home/presentation/home_shell.dart';
import 'package:authenticator/features/onboarding/data/onboarding-local-store.dart';
import 'package:authenticator/features/onboarding/presentation/onboarding-flow-screen.dart';
import 'package:authenticator/features/settings/settings-local-store.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({
    required this.themeMode,
    required this.onThemeModeChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode mode) onThemeModeChanged;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap>
    with WidgetsBindingObserver {
  final OnboardingLocalStore _onboardingStore = OnboardingLocalStore();
  final PinVerifierService _pinVerifierService = PinVerifierService(
    const FlutterSecureStorageService(),
  );
  final BiometricAuthService _biometricAuthService = BiometricAuthService();
  final SettingsLocalStore _settingsStore = SettingsLocalStore();

  _BootstrapState _bootstrapState = _BootstrapState.loading;
  bool _biometricsEnabled = false;
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeBootstrapState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        if (_bootstrapState == _BootstrapState.home) {
          _backgroundedAt = DateTime.now();
        }
        return;
      case AppLifecycleState.resumed:
        _maybeLockAfterResume();
        return;
      case AppLifecycleState.detached:
      case AppLifecycleState.inactive:
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return switch (_bootstrapState) {
      _BootstrapState.home => HomeShell(
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
      ),
      _BootstrapState.locked => AppLockScreen(
        pinVerifierService: _pinVerifierService,
        biometricAuthService: _biometricAuthService,
        biometricsEnabled: _biometricsEnabled,
        onUnlocked: _unlock,
        onStartOver: _startOver,
      ),
      _BootstrapState.onboarding => OnboardingFlowScreen(
        onFinished: _completeOnboarding,
      ),
      _BootstrapState.loading => const _BootstrapLoadingScreen(),
    };
  }

  Future<void> _initializeBootstrapState() async {
    final state = await _loadBootstrapState();
    if (!mounted) return;

    setState(() {
      _bootstrapState = state;
    });
  }

  Future<void> _completeOnboarding(String? pin, bool biometricsEnabled) async {
    if (pin != null && pin.isNotEmpty) {
      await _pinVerifierService.savePin(pin);
    }

    await _onboardingStore.setBiometricsEnabled(biometricsEnabled);
    await _onboardingStore.setOnboardingCompleted(true);

    if (!mounted) return;
    setState(() {
      _biometricsEnabled = biometricsEnabled;
      _bootstrapState = pin != null && pin.isNotEmpty
          ? _BootstrapState.locked
          : _BootstrapState.home;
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
      _biometricsEnabled = await _onboardingStore.isBiometricsEnabled();
      return _BootstrapState.locked;
    }

    return _BootstrapState.home;
  }

  Future<void> _maybeLockAfterResume() async {
    if (_bootstrapState != _BootstrapState.home || _backgroundedAt == null) {
      return;
    }

    final hasPin = await _pinVerifierService.hasPin();
    final backgroundedAt = _backgroundedAt;
    _backgroundedAt = null;
    if (!hasPin || backgroundedAt == null) return;

    final autoLockTimeout = await _settingsStore.getAutoLockTimeout();
    final elapsed = DateTime.now().difference(backgroundedAt);
    if (elapsed < autoLockTimeout || !mounted) return;

    _biometricsEnabled = await _onboardingStore.isBiometricsEnabled();
    setState(() {
      _bootstrapState = _BootstrapState.locked;
    });
  }

  void _unlock() {
    setState(() {
      _backgroundedAt = null;
      _bootstrapState = _BootstrapState.home;
    });
  }

  Future<void> _startOver() async {
    // Show loading state while wiping data
    setState(() {
      _bootstrapState = _BootstrapState.loading;
    });

    try {
      // Wipe SharedPreferences (settings, onboarding state, accounts metadata)
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // Wipe secure storage (PIN, encryption keys, secrets)
      const secureStorage = FlutterSecureStorageService();
      await secureStorage.deleteAll();

      // Small delay for better UX
      await Future<void>.delayed(const Duration(milliseconds: 500));
    } finally {
      if (mounted) {
        setState(() {
          _backgroundedAt = null;
          _biometricsEnabled = false;
          _bootstrapState = _BootstrapState.onboarding;
        });
      }
    }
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
