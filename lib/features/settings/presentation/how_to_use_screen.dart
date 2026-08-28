import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/features/settings/data/how_to_use_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

class HowToUseScreen extends StatefulWidget {
  const HowToUseScreen({super.key});

  @override
  State<HowToUseScreen> createState() => _HowToUseScreenState();
}

class _HowToUseScreenState extends State<HowToUseScreen> {
  final HowToUseRepository _repository = HowToUseRepository();
  late Future<HowToUseContentBundle> _contentFuture;

  @override
  void initState() {
    super.initState();
    _contentFuture = _repository.load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<HowToUseContentBundle>(
      future: _contentFuture,
      builder: (context, snapshot) {
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              elevation: 0,
              centerTitle: true,
              title: const Text('How to use'),
            ),
            body: SafeArea(
              child: switch (snapshot.connectionState) {
                ConnectionState.done when snapshot.hasData => _HowToUseContentView(
                  bundle: snapshot.data!,
                ),
                ConnectionState.done => _LoadFailureState(
                  error: snapshot.error,
                  onRetry: () {
                    setState(() {
                      _contentFuture = _repository.load();
                    });
                  },
                ),
                _ => const Center(child: CircularProgressIndicator.adaptive()),
              },
            ),
          ),
        );
      },
    );
  }
}

class _HowToUseContentView extends StatelessWidget {
  const _HowToUseContentView({required this.bundle});

  final HowToUseContentBundle bundle;

  @override
  Widget build(BuildContext context) {
    final helpCollection = bundle.collectionById('help');
    final guidesCollection = bundle.collectionById('guides');
    final tabBarTheme = Theme.of(context).textTheme.titleLarge;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: context.appThemeColors.surface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: AppColors.blackButton,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  labelColor: AppColors.white,
                  unselectedLabelColor: context.appThemeColors.textSecondary,
                  labelStyle: tabBarTheme,
                  unselectedLabelStyle: tabBarTheme,
                  tabs: const [
                    Tab(text: 'Help'),
                    Tab(text: 'Guides'),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: TabBarView(
                children: [
                  _HelpCollectionTab(collection: helpCollection),
                  _GuidesCollectionTab(collection: guidesCollection),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HelpCollectionTab extends StatelessWidget {
  const _HelpCollectionTab({required this.collection});

  final HowToUseCollection collection;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        _CollectionIntroCard(
          title: collection.title,
          description: collection.description,
        ),
        const SizedBox(height: AppSpacing.xl),
        for (final section in collection.sections) ...[
          Text(section.title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.md),
          Container(
            decoration: BoxDecoration(
              color: context.appThemeColors.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                for (final article in section.articles) ...[
                  _HelpArticleRow(article: article),
                  if (article != section.articles.last)
                    Padding(
                      padding: const EdgeInsets.only(left: 76),
                      child: Divider(
                        height: 1,
                        color: context.appThemeColors.separator,
                      ),
                    ),
                ],
              ],
            ),
          ),
          if (section != collection.sections.last)
            const SizedBox(height: AppSpacing.xl),
        ],
      ],
    );
  }
}

class _GuidesCollectionTab extends StatelessWidget {
  const _GuidesCollectionTab({required this.collection});

  final HowToUseCollection collection;

  @override
  Widget build(BuildContext context) {
    final articles = collection.sections.expand((section) => section.articles).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 820 ? 3 : width >= 560 ? 2 : 1;
        final childAspectRatio = width >= 820 ? 0.86 : width >= 560 ? 0.9 : 1.15;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            _CollectionIntroCard(
              title: '2FA Guides',
              description: collection.description,
            ),
            const SizedBox(height: AppSpacing.xl),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: childAspectRatio,
              ),
              itemCount: articles.length,
              itemBuilder: (context, index) {
                return _GuideArticleCard(article: articles[index]);
              },
            ),
          ],
        );
      },
    );
  }
}

class _CollectionIntroCard extends StatelessWidget {
  const _CollectionIntroCard({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.appThemeColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(description, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _HelpArticleRow extends StatelessWidget {
  const _HelpArticleRow({required this.article});

  final HowToUseArticle article;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _openArticle(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.orange.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: AppColors.orange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (article.summary.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        article.summary,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: context.appThemeColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openArticle(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HowToUseArticleScreen(article: article),
      ),
    );
  }
}

class _GuideArticleCard extends StatelessWidget {
  const _GuideArticleCard({required this.article});

  final HowToUseArticle article;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _openArticle(context),
        child: Container(
          decoration: BoxDecoration(
            color: context.appThemeColors.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.appThemeColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: _ArticleImage(
                    assetPath: article.heroImageAssetPath,
                    semanticLabel: article.heroImageAlt ?? article.title,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if ((article.publishedAtLabel ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        article.publishedAtLabel!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openArticle(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HowToUseArticleScreen(article: article),
      ),
    );
  }
}

class HowToUseArticleScreen extends StatelessWidget {
  const HowToUseArticleScreen({required this.article, super.key});

  final HowToUseArticle article;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: Text(article.kind == 'guide' ? 'Guide' : 'Help'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: article.kind == 'guide'
                  ? _GuideArticleDetail(article: article)
                  : _HelpArticleDetail(article: article),
            ),
          ),
        ),
      ),
    );
  }
}

class _GuideArticleDetail extends StatelessWidget {
  const _GuideArticleDetail({required this.article});

  final HowToUseArticle article;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (article.heroImageAssetPath != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: context.appThemeColors.surface,
              borderRadius: BorderRadius.circular(28),
            ),
            child: SizedBox(
              height: 180,
              child: _ArticleImage(
                assetPath: article.heroImageAssetPath,
                semanticLabel: article.heroImageAlt ?? article.title,
                fit: BoxFit.contain,
              ),
            ),
          ),
        if (article.heroImageAssetPath != null) const SizedBox(height: AppSpacing.xl),
        Text(article.title, style: Theme.of(context).textTheme.displayLarge),
        if (article.summary.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(article.summary, style: Theme.of(context).textTheme.bodyMedium),
        ],
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            if ((article.publishedAtLabel ?? '').isNotEmpty)
              _DetailChip(label: article.publishedAtLabel!),
            _DetailChip(label: '${article.steps.length} steps'),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        for (final step in article.steps) ...[
          _GuideStepCard(step: step),
          if (step != article.steps.last) const SizedBox(height: AppSpacing.lg),
        ],
        if (article.blocks.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          _BlockList(blocks: article.blocks),
        ],
      ],
    );
  }
}

class _HelpArticleDetail extends StatelessWidget {
  const _HelpArticleDetail({required this.article});

  final HowToUseArticle article;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.orange.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Text(
            'FAQ article',
            style: TextStyle(
              color: AppColors.orange,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(article.title, style: Theme.of(context).textTheme.displayLarge),
        if (article.summary.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(article.summary, style: Theme.of(context).textTheme.bodyMedium),
        ],
        const SizedBox(height: AppSpacing.xl),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: context.appThemeColors.surface,
            borderRadius: BorderRadius.circular(28),
          ),
          child: _BlockList(blocks: article.blocks),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextButton.icon(
          onPressed: () => _openOriginal(context),
          icon: const Icon(Icons.open_in_new_rounded),
          label: const Text('Open original article'),
        ),
      ],
    );
  }

  Future<void> _openOriginal(BuildContext context) async {
    final uri = Uri.parse(article.sourceUrl);
    final didLaunch = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            didLaunch ? 'Opened original article.' : 'Could not open original article.',
          ),
        ),
      );
  }
}

class _GuideStepCard extends StatelessWidget {
  const _GuideStepCard({required this.step});

  final HowToUseArticleStep step;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.blackButton,
            shape: BoxShape.circle,
          ),
          child: Text(
            step.badgeLabel,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.white,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.appThemeColors.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step.title, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.md),
                _BlockList(blocks: step.blocks),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BlockList extends StatelessWidget {
  const _BlockList({required this.blocks});

  final List<HowToUseContentBlock> blocks;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < blocks.length; index++) ...[
          _BlockView(block: blocks[index]),
          if (index < blocks.length - 1) const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _BlockView extends StatelessWidget {
  const _BlockView({required this.block});

  final HowToUseContentBlock block;

  @override
  Widget build(BuildContext context) {
    return switch (block) {
      HowToUseHeadingBlock heading => Text(
        heading.text,
        style: heading.level <= 2
            ? Theme.of(context).textTheme.headlineMedium
            : Theme.of(context).textTheme.titleLarge,
      ),
      HowToUseListBlock list => _ListBlockView(block: list),
      HowToUseImageBlock image => _ImageBlockView(block: image),
      HowToUseParagraphBlock paragraph => Text(
        paragraph.text,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    };
  }
}

class _ListBlockView extends StatelessWidget {
  const _ListBlockView({required this.block});

  final HowToUseListBlock block;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < block.items.length; index++) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  block.style == 'ordered' ? '${index + 1}.' : '•',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  block.items[index],
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
          if (index < block.items.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _ImageBlockView extends StatelessWidget {
  const _ImageBlockView({required this.block});

  final HowToUseImageBlock block;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: DecoratedBox(
              decoration: BoxDecoration(color: context.appThemeColors.surfaceSoft),
              child: _ArticleImage(
                assetPath: block.assetPath,
                semanticLabel: block.alt,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        if ((block.caption ?? '').isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(block.caption!, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ],
    );
  }
}

class _ArticleImage extends StatelessWidget {
  const _ArticleImage({
    required this.assetPath,
    required this.semanticLabel,
    required this.fit,
  });

  final String? assetPath;
  final String semanticLabel;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final asset = assetPath;
    if (asset == null || asset.isEmpty) {
      return const SizedBox.shrink();
    }

    if (asset.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(asset, fit: fit, semanticsLabel: semanticLabel);
    }

    return Image.asset(
      asset,
      fit: fit,
      semanticLabel: semanticLabel,
      errorBuilder: (_, _, _) => Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: context.appThemeColors.textMuted,
        ),
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: context.appThemeColors.surface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}

class _LoadFailureState extends StatelessWidget {
  const _LoadFailureState({
    required this.error,
    required this.onRetry,
  });

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 36),
            const SizedBox(height: AppSpacing.md),
            Text(
              'How to use content could not be loaded.',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                '$error',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
