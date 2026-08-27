import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/data/models/password-entry-draft.dart';
import 'package:flutter/material.dart';

class PasswordEntryListCard extends StatelessWidget {
  const PasswordEntryListCard({required this.entry, this.onTap, super.key});

  final PasswordEntryDraft entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: themeColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: themeColors.surfaceSoft,
              foregroundColor: themeColors.textPrimary,
              child: Text(_monogram()),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.serviceName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _subtitle(),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: themeColors.textSecondary),
          ],
        ),
      ),
    );
  }

  String _monogram() {
    if (entry.iconKey == 'microsoft') return 'MS';
    if (entry.iconKey == 'github') return 'GH';
    if (entry.iconKey == 'google') return 'G';
    return entry.serviceName.isEmpty ? '?' : entry.serviceName.characters.first;
  }

  String _subtitle() {
    if (entry.username.trim().isNotEmpty) return entry.username.trim();

    final host = Uri.tryParse(entry.url)?.host ?? '';
    if (host.isNotEmpty) return host;

    return 'No username';
  }
}
