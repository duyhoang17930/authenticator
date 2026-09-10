import 'package:authenticator/services/icon_cache_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A square rounded-corner icon that shows the real brand logo for a service.
///
/// ## Load order (fast → slow)
///
/// 1. **Bundled asset** — `assets/icons/<domain>.png` packed inside the APK/IPA.
///    Zero network, zero I/O latency. Available for every domain in the
///    predefined list (generated once by `dart run tool/download_icons.dart`).
///
/// 2. **Runtime disk cache** — `service_icons/<domain>.png` in the app's
///    Documents directory. Written by [IconCacheService] on first network fetch.
///    Survives app restarts.
///
/// 3. **Network fetch** — logo.dev → Google Favicon API, handled by
///    [IconCacheService]. Result is written to disk for future launches.
///
/// 4. **Letter avatar** — deterministic color from [label] hash. Never cached;
///    the next launch will retry the network.
///
/// The widget is **stateless at the asset level** — if the asset exists, the
/// [FutureBuilder] resolves almost immediately via Flutter's asset bundle.
/// Unknown domains fall through to [_CachedIconView] (stateful, async).
class FaviconIcon extends StatelessWidget {
  const FaviconIcon({
    required this.url,
    required this.label,
    this.size = 40.0,
    this.borderRadius = 9.0,
    super.key,
  });

  /// Full service URL (e.g. "https://github.com"). Domain is extracted automatically.
  final String url;

  /// Service name shown as letter-avatar when all icon sources fail.
  final String label;

  final double size;
  final double borderRadius;

  // ── Helpers ────────────────────────────────────────────────────────────────

  String? get _domain {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final host = uri.host;
    return host.isEmpty ? null : host;
  }

  /// Must match the sanitise logic in IconCacheService and download_icons.dart.
  static String _sanitize(String domain) =>
      domain.replaceAll(RegExp(r'[^\w\-.]'), '_');

  static String _assetPath(String domain) =>
      'assets/icons/${_sanitize(domain)}.png';

  // ── Fallback avatar ────────────────────────────────────────────────────────

  static const _palette = <Color>[
    Color(0xFF5C6BC0),
    Color(0xFF26A69A),
    Color(0xFF66BB6A),
    Color(0xFFFF7043),
    Color(0xFFEC407A),
    Color(0xFF42A5F5),
    Color(0xFFAB47BC),
    Color(0xFF26C6DA),
    Color(0xFFD4E157),
    Color(0xFFFF8A65),
  ];

  Color _fallbackColor() {
    if (label.isEmpty) return _palette[0];
    final hash = label.codeUnits.fold(0, (h, c) => (h * 31 + c) & 0x7FFFFFFF);
    return _palette[hash % _palette.length];
  }

  String _monogram() {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return '?';
    final words = trimmed.split(RegExp(r'\s+'));
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return trimmed[0].toUpperCase();
  }

  Widget _letterAvatar() {
    return Container(
      width: size,
      height: size,
      color: _fallbackColor(),
      alignment: Alignment.center,
      child: Text(
        _monogram(),
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final domain = _domain;

    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: domain != null
            ? _IconView(
                domain: domain,
                assetPath: _assetPath(domain),
                size: size,
                fallback: _letterAvatar(),
              )
            : _letterAvatar(),
      ),
    );
  }
}

// ── Icon view (handles all three levels) ──────────────────────────────────────

/// Tries:
///   1. Bundled asset (sync-ish, via [rootBundle])
///   2. Runtime disk/network via [IconCacheService]
///   3. Letter avatar fallback
class _IconView extends StatefulWidget {
  const _IconView({
    required this.domain,
    required this.assetPath,
    required this.size,
    required this.fallback,
  });

  final String domain;
  final String assetPath;
  final double size;
  final Widget fallback;

  @override
  State<_IconView> createState() => _IconViewState();
}

class _IconViewState extends State<_IconView> {
  late Future<_IconSource> _future;

  @override
  void initState() {
    super.initState();
    _future = _resolveIcon();
  }

  @override
  void didUpdateWidget(_IconView old) {
    super.didUpdateWidget(old);
    if (old.domain != widget.domain || old.assetPath != widget.assetPath) {
      setState(() {
        _future = _resolveIcon();
      });
    }
  }

  /// Returns the best available [_IconSource] for this domain.
  Future<_IconSource> _resolveIcon() async {
    try {
      // ── Level 1: Bundled asset ─────────────────────────────────────────────
      try {
        final data = await rootBundle.load(widget.assetPath);
        if (data.lengthInBytes > 0) {
          debugPrint('[FaviconIcon] asset-hit: ${widget.assetPath}');
          return _IconSource.asset(widget.assetPath);
        }
      } catch (_) {
        // Asset not bundled → fall through to runtime cache.
      }

      // ── Levels 2 & 3: Runtime disk cache + network ─────────────────────────
      // Add a hard timeout here to absolutely guarantee it never spins forever
      // even if the underlying service has a bug.
      final bytes = await IconCacheService.instance
          .resolve(widget.domain)
          .timeout(const Duration(seconds: 15));
          
      if (bytes != null) {
        return _IconSource.memory(bytes);
      }
    } catch (e, st) {
      debugPrint('[FaviconIcon] Fatal error resolving icon for ${widget.domain}:\n$e\n$st');
    }

    // ── Level 4: Letter avatar ─────────────────────────────────────────────
    // Any failure or null byte returns the fallback.
    return const _IconSource.letterAvatar();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_IconSource>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _ShimmerBox(size: widget.size, fallback: widget.fallback);
        }

        final source = snapshot.data;
        if (source == null) return widget.fallback;

        return switch (source.kind) {
          _SourceKind.asset => Image.asset(
              source.assetPath!,
              width: widget.size,
              height: widget.size,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => widget.fallback,
            ),
          _SourceKind.memory => Image.memory(
              source.bytes!,
              width: widget.size,
              height: widget.size,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => widget.fallback,
            ),
          _SourceKind.letterAvatar => widget.fallback,
        };
      },
    );
  }
}

// ── Value types ────────────────────────────────────────────────────────────────

enum _SourceKind { asset, memory, letterAvatar }

class _IconSource {
  const _IconSource._({
    required this.kind,
    this.assetPath,
    this.bytes,
  });

  const _IconSource.asset(String path)
      : this._(kind: _SourceKind.asset, assetPath: path);

  const _IconSource.memory(Uint8List b)
      : this._(kind: _SourceKind.memory, bytes: b);

  const _IconSource.letterAvatar()
      : this._(kind: _SourceKind.letterAvatar);

  final _SourceKind kind;
  final String? assetPath;
  final Uint8List? bytes;
}

// ── Shimmer placeholder ────────────────────────────────────────────────────────

class _ShimmerBox extends StatefulWidget {
  const _ShimmerBox({required this.size, required this.fallback});

  final double size;
  final Widget fallback;

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        widget.fallback,
        AnimatedBuilder(
          animation: _animation,
          builder: (_, __) => Container(
            width: widget.size,
            height: widget.size,
            color: Colors.white.withValues(alpha: _animation.value),
          ),
        ),
        SizedBox(
          width: widget.size * 0.4,
          height: widget.size * 0.4,
          child: const CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}
