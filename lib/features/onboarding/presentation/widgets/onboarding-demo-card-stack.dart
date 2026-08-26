import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/features/onboarding/presentation/widgets/onboarding-demo-account-card.dart';
import 'package:flutter/material.dart';

class OnboardingDemoCardStack extends StatelessWidget {
  const OnboardingDemoCardStack({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 340,
      height: 310,
      child: Stack(
        clipBehavior: Clip.none,
        children: const [
          Positioned(
            left: 28,
            top: 124,
            child: Opacity(
              opacity: 0.55,
              child: Transform.scale(
                scale: 0.92,
                child: OnboardingDemoAccountCard(
                  provider: 'Facebook',
                  account: 'emma@facebook.com',
                  otp: '184 221',
                  color: Color(0xFF4F7CF7),
                ),
              ),
            ),
          ),
          Positioned(
            left: 6,
            top: 82,
            child: Opacity(
              opacity: 0.72,
              child: Transform.scale(
                scale: 0.96,
                child: OnboardingDemoAccountCard(
                  provider: 'Microsoft',
                  account: 'emma@outlook.com',
                  otp: '925 640',
                  color: Color(0xFF5CA6F9),
                ),
              ),
            ),
          ),
          Positioned(
            left: 48,
            top: 38,
            child: OnboardingDemoAccountCard(
              provider: 'Google',
              account: 'emma@gmail.com',
              otp: '352 090',
              color: AppColors.bluePrimary,
            ),
          ),
          Positioned(
            left: 94,
            top: 0,
            child: OnboardingDemoAccountCard(
              provider: 'Binance',
              account: 'emma@binance.com',
              otp: '708 912',
              color: AppColors.orange,
            ),
          ),
        ],
      ),
    );
  }
}
