import 'package:authenticator/features/settings/data/vault_snapshot_service.dart';
import 'package:flutter/services.dart';

class ICloudSyncService {
  ICloudSyncService({VaultSnapshotService? snapshotService})
    : _snapshotService = snapshotService ?? VaultSnapshotService();

  static const _channel = MethodChannel('app.authenticator/icloud_sync');

  final VaultSnapshotService _snapshotService;

  Future<ICloudSyncStatus> getStatus() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'getStatus',
      );
      return ICloudSyncStatus.fromMap(result ?? const <String, dynamic>{});
    } on MissingPluginException {
      return const ICloudSyncStatus(
        isSupported: false,
        accountStatus: ICloudAccountStatus.unsupported,
        hasRemoteSnapshot: false,
      );
    } on PlatformException catch (error) {
      throw ICloudSyncException(_messageFromError(error));
    }
  }

  Future<ICloudSyncStatus> pushCurrentVault() async {
    try {
      final payload = await _snapshotService.exportSnapshotJson();
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'pushSnapshot',
        {'payload': payload},
      );
      return ICloudSyncStatus.fromMap(result ?? const <String, dynamic>{});
    } on MissingPluginException {
      throw const ICloudSyncException(
        'iCloud sync is only available on Apple devices.',
      );
    } on VaultSnapshotException catch (error) {
      throw ICloudSyncException(error.message);
    } on PlatformException catch (error) {
      throw ICloudSyncException(_messageFromError(error));
    }
  }

  Future<ICloudPullResult> pullLatestVault() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'pullSnapshot',
      );
      final map = result ?? const <String, dynamic>{};
      final payload = map['payload'] as String? ?? '';
      final status = ICloudSyncStatus.fromMap(map);
      final restoreResult = await _snapshotService.restoreSnapshotJson(payload);
      return ICloudPullResult(status: status, restoreResult: restoreResult);
    } on MissingPluginException {
      throw const ICloudSyncException(
        'iCloud sync is only available on Apple devices.',
      );
    } on VaultSnapshotException catch (error) {
      throw ICloudSyncException(error.message);
    } on PlatformException catch (error) {
      throw ICloudSyncException(_messageFromError(error));
    }
  }

  String _messageFromError(PlatformException error) {
    final message = error.message?.trim();
    if (message != null && message.isNotEmpty) {
      return message;
    }
    return 'iCloud sync is not available right now.';
  }
}

class ICloudPullResult {
  const ICloudPullResult({required this.status, required this.restoreResult});

  final ICloudSyncStatus status;
  final VaultRestoreResult restoreResult;
}

class ICloudSyncStatus {
  const ICloudSyncStatus({
    required this.isSupported,
    required this.accountStatus,
    required this.hasRemoteSnapshot,
    this.remoteModifiedAt,
    this.containerIdentifier,
    this.deviceName,
  });

  final bool isSupported;
  final ICloudAccountStatus accountStatus;
  final bool hasRemoteSnapshot;
  final DateTime? remoteModifiedAt;
  final String? containerIdentifier;
  final String? deviceName;

  bool get isAvailable => accountStatus == ICloudAccountStatus.available;

  factory ICloudSyncStatus.fromMap(Map<String, dynamic> map) {
    return ICloudSyncStatus(
      isSupported: map['isSupported'] as bool? ?? false,
      accountStatus: ICloudAccountStatus.fromId(
        map['accountStatus'] as String? ?? 'unsupported',
      ),
      hasRemoteSnapshot: map['hasRemoteSnapshot'] as bool? ?? false,
      remoteModifiedAt: _parseDateTime(map['remoteModifiedAt'] as String?),
      containerIdentifier: map['containerIdentifier'] as String?,
      deviceName: map['deviceName'] as String?,
    );
  }

  static DateTime? _parseDateTime(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }
}

enum ICloudAccountStatus {
  available('available'),
  noAccount('noAccount'),
  restricted('restricted'),
  temporarilyUnavailable('temporarilyUnavailable'),
  couldNotDetermine('couldNotDetermine'),
  unsupported('unsupported');

  const ICloudAccountStatus(this.id);

  final String id;

  static ICloudAccountStatus fromId(String id) {
    for (final value in values) {
      if (value.id == id) return value;
    }
    return unsupported;
  }
}

class ICloudSyncException implements Exception {
  const ICloudSyncException(this.message);

  final String message;

  @override
  String toString() => message;
}
