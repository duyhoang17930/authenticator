import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/widgets/favicon_icon.dart';
import 'package:authenticator/data/models/password-entry-draft.dart';
import 'package:authenticator/features/passwords/presentation/password-entry-form-screen.dart';
import 'package:flutter/material.dart';

class PasswordTemplateSelectionScreen extends StatefulWidget {
  const PasswordTemplateSelectionScreen({super.key});

  @override
  State<PasswordTemplateSelectionScreen> createState() =>
      _PasswordTemplateSelectionScreenState();
}

class _PasswordTemplateSelectionScreenState
    extends State<PasswordTemplateSelectionScreen> {
  final _searchController = TextEditingController();

  static const _templates = [
    // ── Mạng xã hội & Giải trí ───────────────────────────────────
    _PasswordTemplate('Facebook',       'https://facebook.com'),
    _PasswordTemplate('Instagram',      'https://instagram.com'),
    _PasswordTemplate('TikTok',         'https://tiktok.com'),
    _PasswordTemplate('YouTube',        'https://youtube.com'),
    _PasswordTemplate('Twitter / X',    'https://x.com'),
    _PasswordTemplate('Snapchat',       'https://snapchat.com'),
    _PasswordTemplate('Pinterest',      'https://pinterest.com'),
    _PasswordTemplate('Reddit',         'https://reddit.com'),
    _PasswordTemplate('Discord',        'https://discord.com'),
    _PasswordTemplate('Telegram',       'https://telegram.org'),
    _PasswordTemplate('WhatsApp',       'https://whatsapp.com'),
    _PasswordTemplate('Signal',         'https://signal.org'),
    _PasswordTemplate('Spotify',        'https://spotify.com'),
    _PasswordTemplate('Netflix',        'https://netflix.com'),
    _PasswordTemplate('YouTube Music',  'https://music.youtube.com'),
    _PasswordTemplate('Twitch',         'https://twitch.tv'),
    _PasswordTemplate('Disney+',        'https://disneyplus.com'),
    _PasswordTemplate('Hulu',           'https://hulu.com'),

    // ── Email & Làm việc ─────────────────────────────────────────
    _PasswordTemplate('Gmail',          'https://gmail.com'),
    _PasswordTemplate('Outlook',        'https://outlook.com'),
    _PasswordTemplate('ProtonMail',     'https://proton.me'),
    _PasswordTemplate('Yahoo Mail',     'https://yahoo.com'),
    _PasswordTemplate('iCloud Mail',    'https://icloud.com'),
    _PasswordTemplate('Slack',          'https://slack.com'),
    _PasswordTemplate('Notion',         'https://notion.so'),
    _PasswordTemplate('Zoom',           'https://zoom.us'),
    _PasswordTemplate('Google Drive',   'https://drive.google.com'),
    _PasswordTemplate('Dropbox',        'https://dropbox.com'),
    _PasswordTemplate('Microsoft Teams','https://teams.microsoft.com'),
    _PasswordTemplate('Trello',         'https://trello.com'),
    _PasswordTemplate('Asana',          'https://asana.com'),
    _PasswordTemplate('Jira',           'https://atlassian.com'),
    _PasswordTemplate('Figma',          'https://figma.com'),
    _PasswordTemplate('Canva',          'https://canva.com'),
    _PasswordTemplate('Miro',           'https://miro.com'),
    _PasswordTemplate('Monday.com',     'https://monday.com'),
    _PasswordTemplate('Airtable',       'https://airtable.com'),
    _PasswordTemplate('ClickUp',        'https://clickup.com'),
    _PasswordTemplate('Linear',         'https://linear.app'),
    _PasswordTemplate('Todoist',        'https://todoist.com'),

    // ── Mua sắm & Tài chính ──────────────────────────────────────
    _PasswordTemplate('Amazon',         'https://amazon.com'),
    _PasswordTemplate('eBay',           'https://ebay.com'),
    _PasswordTemplate('Shopee',         'https://shopee.vn'),
    _PasswordTemplate('Lazada',         'https://lazada.vn'),
    _PasswordTemplate('Tiki',           'https://tiki.vn'),
    _PasswordTemplate('PayPal',         'https://paypal.com'),
    _PasswordTemplate('MoMo',           'https://momo.vn'),
    _PasswordTemplate('Stripe',         'https://stripe.com'),
    _PasswordTemplate('Wise',           'https://wise.com'),
    _PasswordTemplate('Revolut',        'https://revolut.com'),
    _PasswordTemplate('Coinbase',       'https://coinbase.com'),
    _PasswordTemplate('Binance',        'https://binance.com'),
    _PasswordTemplate('American Express','https://americanexpress.com'),

    // ── Dev & Công nghệ ──────────────────────────────────────────
    _PasswordTemplate('GitHub',         'https://github.com'),
    _PasswordTemplate('GitLab',         'https://gitlab.com'),
    _PasswordTemplate('Bitbucket',      'https://bitbucket.org'),
    _PasswordTemplate('Vercel',         'https://vercel.com'),
    _PasswordTemplate('Netlify',        'https://netlify.com'),
    _PasswordTemplate('AWS',            'https://aws.amazon.com'),
    _PasswordTemplate('Google Cloud',   'https://cloud.google.com'),
    _PasswordTemplate('Azure',          'https://azure.microsoft.com'),
    _PasswordTemplate('DigitalOcean',   'https://digitalocean.com'),
    _PasswordTemplate('Cloudflare',     'https://cloudflare.com'),
    _PasswordTemplate('Heroku',         'https://heroku.com'),
    _PasswordTemplate('Docker Hub',     'https://hub.docker.com'),
    _PasswordTemplate('npm',            'https://npmjs.com'),
    _PasswordTemplate('Stack Overflow', 'https://stackoverflow.com'),
    _PasswordTemplate('JetBrains',      'https://jetbrains.com'),
    _PasswordTemplate('1Password',      'https://1password.com'),
    _PasswordTemplate('Bitwarden',      'https://bitwarden.com'),
    _PasswordTemplate('Akamai',         'https://akamai.com'),

    // ── Game ─────────────────────────────────────────────────────
    _PasswordTemplate('Steam',          'https://store.steampowered.com'),
    _PasswordTemplate('Epic Games',     'https://epicgames.com'),
    _PasswordTemplate('Riot Games',     'https://riotgames.com'),
    _PasswordTemplate('PlayStation',    'https://playstation.com'),
    _PasswordTemplate('Xbox',           'https://xbox.com'),
    _PasswordTemplate('Nintendo',       'https://nintendo.com'),
    _PasswordTemplate('EA',             'https://ea.com'),
    _PasswordTemplate('Activision',     'https://activision.com'),

    // ── Du lịch & Vận chuyển ─────────────────────────────────────
    _PasswordTemplate('Airbnb',         'https://airbnb.com'),
    _PasswordTemplate('Booking.com',    'https://booking.com'),
    _PasswordTemplate('Expedia',        'https://expedia.com'),
    _PasswordTemplate('Uber',           'https://uber.com'),
    _PasswordTemplate('American Airlines','https://aa.com'),
    _PasswordTemplate('United Airlines','https://united.com'),
    _PasswordTemplate('Delta',          'https://delta.com'),

    // ── Thiết kế & Sáng tạo ──────────────────────────────────────
    _PasswordTemplate('Adobe',          'https://adobe.com'),

    // ── Bảo mật & VPN ────────────────────────────────────────────
    _PasswordTemplate('NordVPN',        'https://nordvpn.com'),
    _PasswordTemplate('ExpressVPN',     'https://expressvpn.com'),
    _PasswordTemplate('Authy',          'https://authy.com'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        centerTitle: true,
        title: const Text('Add password'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _ClearButton(controller: _searchController),
                      filled: true,
                      fillColor: context.appThemeColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _AddPasswordTemplateCard(onTap: _openCustomForm),
                  const SizedBox(height: AppSpacing.xl),
                  Expanded(
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _searchController,
                      builder: (context, value, _) {
                        final query = value.text.trim().toLowerCase();
                        final templates = _templates.where((template) {
                          return template.title.toLowerCase().contains(query) ||
                              template.url.toLowerCase().contains(query);
                        }).toList();

                        if (templates.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 48,
                                  color: context.appThemeColors.textSecondary
                                      .withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  "No services found matching '${value.text}'",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: context.appThemeColors.textSecondary,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.separated(
                          itemCount: templates.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final template = templates[index];
                            return _PasswordTemplateCard(
                              template: template,
                              onTap: () => _openTemplateForm(template),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openCustomForm() async {
    final draft = await Navigator.of(context).push<PasswordEntryDraft>(
      MaterialPageRoute(builder: (_) => const PasswordEntryFormScreen()),
    );
    _handleDraftSaved(draft);
  }

  Future<void> _openTemplateForm(_PasswordTemplate template) async {
    final draft = await Navigator.of(context).push<PasswordEntryDraft>(
      MaterialPageRoute(
        builder: (_) => PasswordEntryFormScreen(
          initialServiceName: template.title.replaceFirst(' Login', ''),
          initialUrl: template.url,
        ),
      ),
    );
    _handleDraftSaved(draft);
  }

  void _handleDraftSaved(PasswordEntryDraft? draft) {
    if (!mounted || draft == null) return;
    Navigator.of(context).pop(draft);
  }
}

class _AddPasswordTemplateCard extends StatelessWidget {
  const _AddPasswordTemplateCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.appThemeColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.bluePrimary.withValues(alpha: 0.35),
            width: 1.5,
          ),
        ),
        child: const Row(
          children: [
            Icon(Icons.add_rounded, color: AppColors.bluePrimary),
            SizedBox(width: 12),
            Text('Add new'),
          ],
        ),
      ),
    );
  }
}

class _PasswordTemplateCard extends StatelessWidget {
  const _PasswordTemplateCard({required this.template, required this.onTap});

  final _PasswordTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: themeColors.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            FaviconIcon(url: template.url, label: template.title),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    template.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    template.url,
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
}

class _PasswordTemplate {
  const _PasswordTemplate(this.title, this.url);

  final String title;
  final String url;
}

class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        if (value.text.isEmpty) return const SizedBox.shrink();
        return IconButton(
          icon: const Icon(Icons.clear_rounded),
          onPressed: controller.clear,
          tooltip: 'Clear',
        );
      },
    );
  }
}
