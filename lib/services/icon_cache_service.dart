import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Disk-backed icon cache for service favicons/logos.
///
/// ## Architecture
/// - **Singleton** via [instance] — shared across the entire app.
/// - **Three-level cache**:
///     1. In-memory `Uint8List` map — zero I/O, per-session.
///     2. Disk file (`<appDocDir>/service_icons/<domain>.png`) — survives restarts.
///     3. Network (logo.dev → Google Favicon API) — last resort, 5 s timeout each.
/// - **Deduplication**: concurrent `resolve()` calls for the same domain share a
///   single in-flight `Future`, preventing duplicate network requests and race
///   conditions that previously caused `_writeSafe` to run against a not-yet-
///   created directory.
///
/// ## Cache layout
/// ```
/// <getApplicationDocumentsDirectory()>/service_icons/<domain>.png
/// ```
/// On Android this is typically:
///   `/data/user/0/<package>/app_flutter/service_icons/`
/// Accessible via Android Studio → Device File Explorer →
///   `data/data/<package>/app_flutter/service_icons/`
///
/// ## Cache cleanup
/// ```dart
/// await IconCacheService.instance.evictOldEntries(
///   maxAge: const Duration(days: 30),
///   maxTotalBytes: 10 * 1024 * 1024, // 10 MB
/// );
/// ```
class IconCacheService {
  IconCacheService._();

  // ── Singleton ──────────────────────────────────────────────────────────────

  static final IconCacheService instance = IconCacheService._();

  // ── Configuration ──────────────────────────────────────────────────────────

  /// logo.dev public-key token. Get your own free key at https://logo.dev.
  static const _logoDevToken = 'pk_UBb6cFP0RyuXiQUkJHxkBA';

  static const _timeout = Duration(seconds: 5);

  static const _cacheDirName = 'service_icons';

  // ── Level 1: in-memory cache ───────────────────────────────────────────────

  final Map<String, Uint8List> _memCache = {};
  
  /// Negative cache: domains that we know have no icon.
  final Set<String> _failedDomains = {};

  // ── Deduplication: in-flight futures ──────────────────────────────────────
  // Prevents concurrent resolve() calls for the same domain from spawning
  // multiple network requests and racing on directory creation / file writes.

  final Map<String, Future<Uint8List?>> _inFlight = {};

  // ── Level 2: disk cache directory (resolved once, then cached) ─────────────

  /// Set exactly once; guarded by [_dirCompleter] so concurrent callers wait
  /// for the same initialization rather than each trying to create the dir.
  Directory? _cacheDir;
  Completer<Directory>? _dirCompleter;

  Future<Directory> _getCacheDir() async {
    // Fast path: already initialized.
    if (_cacheDir != null) return _cacheDir!;

    // If another call is already initializing the directory, wait for it.
    if (_dirCompleter != null) return _dirCompleter!.future;

    // We are the first caller — own the initialization.
    _dirCompleter = Completer<Directory>();
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final path = '${appDir.path}${Platform.pathSeparator}$_cacheDirName';
      final dir = Directory(path);

      // Ensure the directory exists before any writes.
      if (!dir.existsSync()) {
        await dir.create(recursive: true);
        debugPrint('[IconCacheService] Created cache dir: $path');
      } else {
        debugPrint('[IconCacheService] Cache dir exists: $path');
      }

      _cacheDir = dir;
      _dirCompleter!.complete(dir);
      return dir;
    } catch (e, st) {
      // Propagate failure so callers can handle it gracefully.
      _dirCompleter!.completeError(e, st);
      _dirCompleter = null; // Allow retry on next call.
      rethrow;
    }
  }

  // ── File helpers ───────────────────────────────────────────────────────────

  static String _sanitize(String domain) =>
      domain.replaceAll(RegExp(r'[^\w\-.]'), '_');

  File _fileFor(Directory dir, String domain) =>
      File('${dir.path}${Platform.pathSeparator}${_sanitize(domain)}.png');

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Returns icon bytes for [domain], going through memory → disk → network.
  ///
  /// Returns `null` when all sources fail (caller should show letter-avatar).
  /// On failure, nothing is written to cache so the next call retries.
  Future<Uint8List?> resolve(String domain) {
    // Reuse an in-flight future if one exists for this domain.
    // This is the key fix: prevents concurrent calls from racing on
    // directory creation and duplicate disk writes.
    return _inFlight[domain] ??= _resolve(domain).whenComplete(
      () => _inFlight.remove(domain),
    );
  }

  Future<Uint8List?> _resolve(String domain) async {
    try {
      // ── Level 1: Memory cache ──────────────────────────────────────────────
      if (_failedDomains.contains(domain)) {
        debugPrint('[IconCacheService] negative-mem-hit: $domain');
        return null;
      }

      final cached = _memCache[domain];
      if (cached != null) {
        debugPrint('[IconCacheService] mem-hit: $domain');
        return cached;
      }

      // ── Level 2: Disk cache ────────────────────────────────────────────────
      Directory dir;
      try {
        dir = await _getCacheDir();
      } catch (e) {
        debugPrint('[IconCacheService] Cannot access cache dir: $e');
        // Fall through to network; we just won't be able to persist.
        return await _fetchAndReturnOnly(domain);
      }

      final file = _fileFor(dir, domain);
      debugPrint('[IconCacheService] Checking disk: ${file.path}');

      if (file.existsSync()) {
        final size = file.statSync().size;
        if (size > 0) {
          final bytes = await file.readAsBytes();
          _memCache[domain] = bytes;
          debugPrint('[IconCacheService] disk-hit: $domain — ${file.path} ($size B)');
          return bytes;
        }
        // Corrupt / empty file — delete so we re-fetch.
        debugPrint('[IconCacheService] Empty cache file, deleting: ${file.path}');
        await file.delete();
      } else {
        debugPrint('[IconCacheService] No disk cache for: $domain');
      }

      // ── Level 3: Network ───────────────────────────────────────────────────
      final bytes = await _fetchFromNetwork(domain);

      if (bytes != null) {
        _memCache[domain] = bytes;
        await _writeToDisk(file, bytes);
        return bytes;
      } else {
        _failedDomains.add(domain);
        debugPrint(
          '[IconCacheService] All sources failed for "$domain". '
          'Domain added to negative memory cache.',
        );
        return null;
      }
    } catch (e, st) {
      debugPrint('[IconCacheService] FATAL ERROR in _resolve for "$domain": $e\n$st');
      _failedDomains.add(domain);
      return null;
    }
  }

  /// Fetch-only path used when the cache directory cannot be accessed.
  /// Results are still stored in memory so the session works correctly.
  Future<Uint8List?> _fetchAndReturnOnly(String domain) async {
    final bytes = await _fetchFromNetwork(domain);
    if (bytes != null) {
      _memCache[domain] = bytes;
    } else {
      _failedDomains.add(domain);
    }
    return bytes;
  }

  /// Removes all in-memory entries without touching disk.
  void clearMemoryCache() {
    _memCache.clear();
    _failedDomains.clear();
    debugPrint('[IconCacheService] In-memory cache cleared.');
  }

  /// Evicts disk files older than [maxAge] **or** when total size exceeds
  /// [maxTotalBytes] (oldest-first). Call once on app startup to keep the
  /// cache from growing indefinitely.
  Future<void> evictOldEntries({
    Duration maxAge = const Duration(days: 30),
    int maxTotalBytes = 10 * 1024 * 1024, // 10 MB
  }) async {
    final Directory dir;
    try {
      dir = await _getCacheDir();
    } catch (e) {
      debugPrint('[IconCacheService] evict: Cannot access cache dir: $e');
      return;
    }

    final files = dir
        .listSync()
        .whereType<File>()
        .toList()
      ..sort(
        (a, b) => a.statSync().modified.compareTo(b.statSync().modified),
      ); // oldest first

    final cutoff = DateTime.now().subtract(maxAge);
    int totalBytes = 0;
    int evictedCount = 0;

    final remaining = <File>[];
    for (final f in files) {
      final stat = f.statSync();
      if (stat.modified.isBefore(cutoff)) {
        await f.delete();
        evictedCount++;
        debugPrint(
          '[IconCacheService] evicted (age > ${maxAge.inDays}d): '
          '${f.uri.pathSegments.last}',
        );
      } else {
        totalBytes += stat.size;
        remaining.add(f);
      }
    }

    if (totalBytes > maxTotalBytes) {
      for (final f in remaining) {
        if (totalBytes <= maxTotalBytes) break;
        final size = f.statSync().size;
        await f.delete();
        totalBytes -= size;
        evictedCount++;
        debugPrint(
          '[IconCacheService] evicted (size cap): ${f.uri.pathSegments.last}',
        );
      }
    }

    _memCache.clear();
    _failedDomains.clear();
    debugPrint(
      '[IconCacheService] Eviction done. '
      'Removed: $evictedCount files. '
      'Remaining: ${remaining.length - evictedCount} files / $totalBytes B',
    );
  }

  // ── Network fetch ──────────────────────────────────────────────────────────

  Future<Uint8List?> _fetchFromNetwork(String domain) async {
    final sources = [
      _IconSource(
        name: 'logo.dev',
        url: Uri.parse(
          'https://img.logo.dev/$domain'
          '?token=$_logoDevToken&size=128&format=png',
        ),
      ),
      _IconSource(
        name: 'Google Favicon',
        url: Uri.parse(
          'https://www.google.com/s2/favicons?domain=$domain&sz=128',
        ),
      ),
    ];

    for (final source in sources) {
      debugPrint('[IconCacheService] [${source.name}] Fetching: ${source.url}');
      final bytes = await _fetchOne(source, domain);
      if (bytes != null) return bytes;
    }
    return null;
  }

  Future<Uint8List?> _fetchOne(_IconSource source, String domain) async {
    final client = HttpClient();
    client.connectionTimeout = _timeout;
    try {
      final req = await client.getUrl(source.url).timeout(_timeout);
      final res = await req.close().timeout(_timeout);

      debugPrint(
        '[IconCacheService] [${source.name}] HTTP ${res.statusCode} for "$domain"',
      );

      if (res.statusCode != 200) {
        return null;
      }

      final chunks = await res.toList().timeout(_timeout);
      final bytes = Uint8List.fromList(chunks.expand((c) => c).toList());

      // Reject suspiciously small payloads (e.g. Google's 1×1 transparent GIF
      // for unknown domains is only ~68 bytes).
      if (bytes.length < 200) {
        debugPrint(
          '[IconCacheService] [${source.name}] Skipping placeholder response '
          '(${bytes.length} B) for "$domain".',
        );
        return null;
      }

      debugPrint(
        '[IconCacheService] [${source.name}] OK — '
        '"$domain" (${bytes.length} B)',
      );
      return bytes;
    } on TimeoutException {
      debugPrint(
        '[IconCacheService] [${source.name}] TIMEOUT (${_timeout.inSeconds}s) '
        'for "$domain".\n'
        '  → Check emulator outbound connectivity.',
      );
      return null;
    } on SocketException catch (e) {
      debugPrint(
        '[IconCacheService] [${source.name}] SOCKET ERROR for "$domain": $e\n'
        '  → Verify android.permission.INTERNET in main/AndroidManifest.xml',
      );
      return null;
    } catch (e, st) {
      debugPrint(
        '[IconCacheService] [${source.name}] UNEXPECTED ERROR for "$domain":\n'
        '  $e\n  $st',
      );
      return null;
    } finally {
      client.close();
    }
  }

  // ── Disk write ─────────────────────────────────────────────────────────────

  Future<void> _writeToDisk(File file, Uint8List bytes) async {
    debugPrint('[IconCacheService] Writing to disk: ${file.path} (${bytes.length} B)...');
    try {
      // Ensure parent directory still exists (defensive — should always be true
      // because _getCacheDir() created it, but guards against external deletion).
      final parent = file.parent;
      if (!parent.existsSync()) {
        debugPrint('[IconCacheService] Re-creating missing cache dir: ${parent.path}');
        await parent.create(recursive: true);
      }

      await file.writeAsBytes(bytes, flush: true);

      // Confirm file was actually written with expected size.
      final writtenSize = file.statSync().size;
      if (writtenSize != bytes.length) {
        debugPrint(
          '[IconCacheService] ⚠ Size mismatch after write! '
          'Expected ${bytes.length} B, got $writtenSize B. Path: ${file.path}',
        );
      } else {
        debugPrint(
          '[IconCacheService] ✓ Cached: ${file.path} ($writtenSize B)',
        );
      }
    } on FileSystemException catch (e) {
      debugPrint(
        '[IconCacheService] ✗ FileSystemException writing "${file.path}":\n'
        '  $e\n'
        '  → Common causes: directory missing, no write permission, disk full.',
      );
    } catch (e, st) {
      debugPrint(
        '[IconCacheService] ✗ Unexpected error writing "${file.path}":\n'
        '  $e\n  $st',
      );
    }
  }
}

// ── Internal value type ────────────────────────────────────────────────────────

class _IconSource {
  const _IconSource({required this.name, required this.url});

  final String name;
  final Uri url;
}
