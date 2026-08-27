import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/widgets/app_primary_button.dart';
import 'package:authenticator/features/onboarding/presentation/widgets/face-id-illustration.dart';
import 'package:flutter/material.dart';

class FaceIdSetupScreen extends StatefulWidget {
  const FaceIdSetupScreen({
    required this.onSkip,
    required this.onContinue,
    super.key,
  });

  final VoidCallback onSkip;
  final ValueChanged<bool> onContinue;

  @override
  State<FaceIdSetupScreen> createState() => _FaceIdSetupScreenState();
}

class _FaceIdSetupScreenState extends State<FaceIdSetupScreen> {
  bool _enabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: widget.onSkip,
                      child: const Text('Skip'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Center(child: FaceIdIllustration()),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    'Protect your account\nwith Face ID',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Advanced security with a single glance.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.appThemeColors.surface,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0A000000),
                          blurRadius: 24,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: SwitchListTile.adaptive(
                      value: _enabled,
                      onChanged: (value) => setState(() => _enabled = value),
                      title: const Text('Face ID'),
                      subtitle: const Text(
                        'Use biometrics to unlock the app faster.',
                      ),
                      secondary: const Icon(
                        Icons.face_retouching_natural_rounded,
                        color: AppColors.bluePrimary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  AppPrimaryButton(
                    label: 'Continue',
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: () => widget.onContinue(_enabled),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
