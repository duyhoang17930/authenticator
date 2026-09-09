import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/features/help/presentation/help_tab.dart';
import 'package:authenticator/features/help/presentation/guides_tab.dart';
import 'package:authenticator/features/settings/presentation/how_to_use_screen.dart';
import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          title: const Text('Help & Guides', style: TextStyle(color: AppColors.textPrimary)),
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
          actions: [
            IconButton(
              icon: const Icon(Icons.menu_book_rounded),
              tooltip: 'How to use',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HowToUseScreen()),
                );
              },
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.security_rounded, color: AppColors.bluePrimary),
                  const SizedBox(width: 8),
                  const Text(
                    'Authenticator App',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const Spacer(),
                  const TabBar(
                    isScrollable: true,
                    indicatorColor: Colors.transparent,
                    labelColor: AppColors.bluePrimary,
                    unselectedLabelColor: AppColors.textSecondary,
                    labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    dividerColor: Colors.transparent,
                    labelPadding: EdgeInsets.symmetric(horizontal: 12),
                    tabs: [
                      Tab(text: 'Help'),
                      Tab(text: 'Guides'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            HelpTab(),
            GuidesTab(),
          ],
        ),
      ),
    );
  }
}
