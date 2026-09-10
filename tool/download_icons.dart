// One-time dev tool: downloads brand icons for all predefined services.
// Saves to assets/icons/<domain>.png for Flutter asset bundling.
//
// Usage (run from the project root):
//   dart run tool/download_icons.dart
//
// Options:
//   --force    Re-download even if the file already exists (default: skip).
//   --dry-run  Print what would be downloaded without actually fetching.
//   --quiet    Suppress per-source detail logs.
//
// Output directory: assets/icons/  (created automatically if missing)
//
// Fetch strategy per domain:
//   1. logo.dev API  (primary — high-quality brand logos)
//   2. Google Favicon API sz=128  (fallback)
//   3. Fail — prints a clear message so you can source the icon manually.

// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

// ── Configuration ──────────────────────────────────────────────────────────────

/// logo.dev public-key token. Get your own free key at https://logo.dev.
const _logoDevToken = 'pk_UBb6cFP0RyuXiQUkJHxkBA';

const _timeout = Duration(seconds: 10);

/// Minimum byte size to accept a response as a real icon.
/// Google returns a 1×1 transparent GIF (~68 B) for unknown domains.
const _minBytes = 200;

/// Output directory relative to the project root.
const _outDir = 'assets/icons';

/// Polite delay between requests to avoid rate-limiting.
const _requestDelay = Duration(milliseconds: 150);

// ── Domain list ────────────────────────────────────────────────────────────────
//
// Keep this in sync with _templates in password-template-selection-screen.dart.
// The script uses domains as file names (sanitised).

const _domains = <String>[
  // ── Identity & Password managers ─────────────────────────────
  '1password.com',
  'bitwarden.com',
  'lastpass.com',
  'dashlane.com',
  'keeper.io',

  // ── Social networks ───────────────────────────────────────────
  'facebook.com',
  'instagram.com',
  'twitter.com',
  'x.com',
  'linkedin.com',
  'pinterest.com',
  'reddit.com',
  'tiktok.com',
  'snapchat.com',
  'discord.com',
  'telegram.org',
  'whatsapp.com',
  'signal.org',

  // ── Google & Apple ecosystem ─────────────────────────────────
  'google.com',
  'gmail.com',
  'apple.com',
  'icloud.com',

  // ── Microsoft ecosystem ───────────────────────────────────────
  'microsoft.com',
  'outlook.com',
  'teams.microsoft.com',
  'azure.microsoft.com',

  // ── Productivity & Collaboration ──────────────────────────────
  'slack.com',
  'notion.so',
  'trello.com',
  'asana.com',
  'monday.com',
  'airtable.com',
  'atlassian.com',
  'zoom.us',
  'dropbox.com',
  'box.com',
  'evernote.com',
  'todoist.com',
  'clickup.com',
  'linear.app',
  'figma.com',
  'miro.com',
  'canva.com',

  // ── Developer & DevOps ───────────────────────────────────────
  'github.com',
  'gitlab.com',
  'bitbucket.org',
  'stackoverflow.com',
  'npmjs.com',
  'hub.docker.com',
  'aws.amazon.com',
  'cloud.google.com',
  'digitalocean.com',
  'heroku.com',
  'netlify.com',
  'vercel.com',
  'cloudflare.com',
  'jetbrains.com',
  'developer.android.com',
  'angular.dev',
  'reactjs.org',
  'nextjs.org',

  // ── Finance & Banking ─────────────────────────────────────────
  'paypal.com',
  'stripe.com',
  'wise.com',
  'revolut.com',
  'americanexpress.com',
  'coinbase.com',
  'binance.com',

  // ── Shopping & E-commerce ─────────────────────────────────────
  'amazon.com',
  'ebay.com',
  'shopify.com',
  'etsy.com',
  'shopee.vn',
  'lazada.vn',
  'tiki.vn',

  // ── Entertainment & Streaming ─────────────────────────────────
  'netflix.com',
  'spotify.com',
  'youtube.com',
  'music.youtube.com',
  'twitch.tv',
  'hulu.com',
  'disneyplus.com',
  'store.steampowered.com',
  'epicgames.com',
  'activision.com',
  'ea.com',
  'riotgames.com',
  'playstation.com',
  'xbox.com',
  'nintendo.com',

  // ── Travel & Ride-sharing ─────────────────────────────────────
  'airbnb.com',
  'booking.com',
  'expedia.com',
  'uber.com',
  'lyft.com',
  'aa.com',
  'united.com',
  'delta.com',

  // ── Email & Communication ─────────────────────────────────────
  'proton.me',
  'yahoo.com',

  // ── Security & VPN ───────────────────────────────────────────
  'nordvpn.com',
  'expressvpn.com',
  'authy.com',
  'akamai.com',

  // ── Food delivery ────────────────────────────────────────────
  'doordash.com',
  'ubereats.com',

  // ── Design & Creative ────────────────────────────────────────
  'adobe.com',

  // ── Business & CRM ───────────────────────────────────────────
  'salesforce.com',
  'hubspot.com',
  'zendesk.com',
  'mailchimp.com',

  // ── Web & CMS ────────────────────────────────────────────────
  'wordpress.com',
  'squarespace.com',
  'wix.com',
  'momo.vn',
  'drive.google.com',
];

// ── Manual overrides ──────────────────────────────────────────────────────────
// Domains that must be skipped even with --force because they were manually
// sourced (e.g., API doesn't have a good icon).
const _manualOverrides = <String>{
  'ebay.com',
};

// ── Entry point ────────────────────────────────────────────────────────────────

bool _quiet = false;

Future<void> main(List<String> args) async {
  final force = args.contains('--force');
  final dryRun = args.contains('--dry-run');
  _quiet = args.contains('--quiet');

  final outDir = Directory(_outDir);
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
    print('📁 Created output directory: ${outDir.path}');
  }

  // Deduplicate while preserving order
  final seen = <String>{};
  final domains = _domains.where(seen.add).toList();

  _banner(domains.length, force: force, dryRun: dryRun);

  int skipped = 0, success = 0, failed = 0;
  final failedDomains = <String>[];

  for (final domain in domains) {
    if (_manualOverrides.contains(domain)) {
      if (!_quiet) print('  🔒 SKIPPED (Manual override): $domain');
      skipped++;
      continue;
    }

    final fileName = '${_sanitize(domain)}.png';
    final outFile = File('${outDir.path}${Platform.pathSeparator}$fileName');

    // Skip if already cached (unless --force)
    if (outFile.existsSync() && !force) {
      final size = outFile.statSync().size;
      print('  ⏭  SKIP   $domain  ($size B)');
      skipped++;
      continue;
    }

    if (dryRun) {
      print('  🔍 DRY    $domain  → $fileName');
      continue;
    }

    final bytes = await _downloadIcon(domain);

    if (bytes != null) {
      await outFile.writeAsBytes(bytes, flush: true);
      // Verify write
      final written = outFile.statSync().size;
      print('  ✅ OK     $domain  → $fileName  ($written B)');
      success++;
    } else {
      print('  ❌ FAIL   $domain');
      failedDomains.add(domain);
      failed++;
    }

    // Polite delay to avoid rate-limiting
    await Future<void>.delayed(_requestDelay);
  }

  if (!dryRun) {
    _generateBundledIconsDart(domains);
  }

  _summary(success, skipped, failed, failedDomains);
}

void _generateBundledIconsDart(List<String> domains) {
  final file = File('lib/core/constants/bundled_icons.dart');
  final buffer = StringBuffer();
  buffer.writeln('const kBundledIconDomains = <String>{');
  
  final sortedDomains = List<String>.from(domains)..sort();
  for (final domain in sortedDomains) {
    buffer.writeln("  '$domain',");
  }
  
  buffer.writeln('};');
  file.writeAsStringSync(buffer.toString());
  print('  📝 Generated lib/core/constants/bundled_icons.dart');
}

// ── Download logic ─────────────────────────────────────────────────────────────

Future<Uint8List?> _downloadIcon(String domain) async {
  // Source 1: logo.dev
  final bytes1 = await _fetch(
    source: 'logo.dev',
    url: Uri.parse(
      'https://img.logo.dev/$domain'
      '?token=$_logoDevToken&size=128&format=png',
    ),
    domain: domain,
  );
  if (bytes1 != null) return bytes1;

  // Source 2: Google Favicon (sz=128)
  final bytes2 = await _fetch(
    source: 'Google Favicon',
    url: Uri.parse(
      'https://www.google.com/s2/favicons?domain=$domain&sz=128',
    ),
    domain: domain,
  );
  return bytes2;
}

Future<Uint8List?> _fetch({
  required String source,
  required Uri url,
  required String domain,
}) async {
  final client = HttpClient();
  client.connectionTimeout = _timeout;
  try {
    final req = await client.getUrl(url).timeout(_timeout);
    req.headers.set(
      HttpHeaders.userAgentHeader,
      'AuthenticatorApp-IconDownloader/1.0 (dev-tool)',
    );
    final res = await req.close().timeout(_timeout);

    if (res.statusCode != 200) {
      _detail('    [$source] HTTP ${res.statusCode}');
      return null;
    }

    final chunks = await res.toList().timeout(_timeout);
    final bytes = Uint8List.fromList(chunks.expand((c) => c).toList());

    if (bytes.length < _minBytes) {
      _detail('    [$source] Skipping — too small (${bytes.length} B, likely placeholder)');
      return null;
    }

    _detail('    [$source] ${bytes.length} B  ✓');
    return bytes;
  } on TimeoutException {
    _detail('    [$source] TIMEOUT after ${_timeout.inSeconds}s');
    return null;
  } on SocketException catch (e) {
    _detail('    [$source] Socket error: $e');
    return null;
  } catch (e) {
    _detail('    [$source] Unexpected error: $e');
    return null;
  } finally {
    client.close();
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────────

/// Sanitise domain to a safe file-system name (mirrors IconCacheService logic).
String _sanitize(String domain) =>
    domain.replaceAll(RegExp(r'[^\w\-.]'), '_');

void _detail(String msg) {
  if (!_quiet) print(msg);
}

void _banner(int count, {required bool force, required bool dryRun}) {
  print('');
  print('╔══════════════════════════════════════════════════════╗');
  print('║          Authenticator — Icon Downloader             ║');
  print('╚══════════════════════════════════════════════════════╝');
  print('  Domains : $count');
  print('  Output  : $_outDir/');
  print('  Force   : $force');
  print('  Dry run : $dryRun');
  print('  Source  : logo.dev → Google Favicon');
  print('');
}

void _summary(
  int success,
  int skipped,
  int failed,
  List<String> failedDomains,
) {
  print('');
  print('──────────────────────────────────────────────────────');
  print('  ✅ Downloaded : $success');
  print('  ⏭  Skipped   : $skipped');
  print('  ❌ Failed     : $failed');
  print('──────────────────────────────────────────────────────');

  if (failedDomains.isNotEmpty) {
    print('');
    print('Domains needing manual icons:');
    for (final d in failedDomains) {
      print('  • $_outDir/${_sanitize(d)}.png   ($d)');
    }
    print('');
    print('Tips for sourcing icons manually:');
    print('  1. Download from the brand\'s official press kit / media kit.');
    print('  2. Save as a square PNG (128×128 px or larger).');
    print('  3. Name the file exactly as shown above.');
    print('  4. Re-run this script — it will skip files that already exist.');
  }

  print('');
  print('Next steps:');
  print('  flutter pub get');
  print('  # Hot-restart the app — bundled assets are now used for known domains.');
  print('');
}
