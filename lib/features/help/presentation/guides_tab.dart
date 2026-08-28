import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_radius.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/features/help/data/help_data.dart';
import 'package:authenticator/features/help/presentation/detail_screen.dart';
import 'package:flutter/material.dart';

class GuidesTab extends StatelessWidget {
  const GuidesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        const SizedBox(height: AppSpacing.lg),
        const Text(
          'Setup Guides',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text(
          'Step-by-step instructions to enable 2FA for your favorite services',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        ...guideList.map((guide) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: _GuideCard(guide: guide),
            )),
      ],
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.guide});

  final GuideItem guide;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DetailScreen(
              title: guide.serviceName,
              contentTitle: guide.title,
              contentBody: '',
              steps: guide.steps,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: SizedBox(
                height: 60,
                child: Image.network(
                  guide.logoUrl,
                  errorBuilder: (context, error, stackTrace) => Text(
                    guide.serviceName,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              guide.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              guide.date,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
