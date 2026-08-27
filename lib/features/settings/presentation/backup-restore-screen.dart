import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/features/settings/data/icloud_sync_service.dart';
import 'package:flutter/material.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({
    required this.accountCount,
    required this.passwordEntryCount,
    required this.onThemeModeRestored,
    required this.onVaultRestored,
    super.key,
  });

  final int accountCount;
  final int passwordEntryCount;
  final Future<void> Function(ThemeMode mode) onThemeModeRestored;
  final Future<void> Function() onVaultRestored;

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  final ICloudSyncService _syncService = ICloudSyncService();

  late Future<ICloudSyncStatus> _statusFuture;
  bool _isUploading = false;
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    _statusFuture = _syncService.getStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
        title: const Text('Sync'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: FutureBuilder<ICloudSyncStatus>(
                future: _statusFuture,
                builder: (context, snapshot) {
                  final status = snapshot.data;
                  final isLoading =
                      snapshot.connectionState != ConnectionState.done &&
                      status == null;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'iCloud sync',
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Sync this vault with your private iCloud storage using CloudKit on supported Apple devices.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _SummaryCard(
                        accountCount: widget.accountCount,
                        passwordEntryCount: widget.passwordEntryCount,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _ICloudStatusCard(
                        status: status,
                        isLoading: isLoading,
                        onRefresh: _refreshStatus,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _SectionCard(
                        title: 'Upload current vault',
                        children: [
                          Text(
                            'Save the vault currently on this device to your private iCloud database. The newest upload replaces the previous cloud copy.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _canUpload(status)
                                  ? _uploadCurrentVault
                                  : null,
                              child: Text(
                                _isUploading
                                    ? 'Uploading...'
                                    : 'Upload to iCloud',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _SectionCard(
                        title: 'Download latest vault',
                        children: [
                          Text(
                            'Replace the vault on this device with the latest copy stored in iCloud.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _canDownload(status)
                                  ? _downloadLatestVault
                                  : null,
                              child: Text(
                                _isDownloading
                                    ? 'Downloading...'
                                    : 'Download from iCloud',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _canUpload(ICloudSyncStatus? status) {
    return !_isUploading && !_isDownloading && (status?.isAvailable ?? false);
  }

  bool _canDownload(ICloudSyncStatus? status) {
    return !_isUploading &&
        !_isDownloading &&
        (status?.isAvailable ?? false) &&
        (status?.hasRemoteSnapshot ?? false);
  }

  Future<void> _refreshStatus() async {
    setState(() {
      _statusFuture = _syncService.getStatus();
    });
  }

  Future<void> _uploadCurrentVault() async {
    setState(() => _isUploading = true);
    try {
      final status = await _syncService.pushCurrentVault();
      if (!mounted) return;

      setState(() {
        _statusFuture = Future<ICloudSyncStatus>.value(status);
      });
      _showMessage('Vault uploaded to iCloud.');
    } on ICloudSyncException catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<void> _downloadLatestVault() async {
    final shouldReplace = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Replace this device vault?'),
          content: const Text(
            'Downloading from iCloud will overwrite the accounts, passwords, PIN state, and settings currently stored on this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Replace'),
            ),
          ],
        );
      },
    );
    if (shouldReplace != true) return;

    setState(() => _isDownloading = true);
    try {
      final result = await _syncService.pullLatestVault();
      await widget.onThemeModeRestored(result.restoreResult.settings.themeMode);
      await widget.onVaultRestored();
      if (!mounted) return;

      setState(() {
        _statusFuture = Future<ICloudSyncStatus>.value(result.status);
      });
      _showMessage(
        'Downloaded ${result.restoreResult.restoredAccountCount} accounts and ${result.restoreResult.restoredPasswordCount} passwords from iCloud.',
      );
    } on ICloudSyncException catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ICloudStatusCard extends StatelessWidget {
  const _ICloudStatusCard({
    required this.status,
    required this.isLoading,
    required this.onRefresh,
  });

  final ICloudSyncStatus? status;
  final bool isLoading;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: themeColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Cloud status',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: isLoading ? null : onRefresh,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(minHeight: 3),
              )
            else ...[
              Text(
                _headline(status),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                _details(status),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _headline(ICloudSyncStatus? status) {
    if (status == null) {
      return 'Could not load iCloud status.';
    }

    return switch (status.accountStatus) {
      ICloudAccountStatus.available =>
        status.hasRemoteSnapshot
            ? 'iCloud sync is available.'
            : 'iCloud is connected, but no cloud vault exists yet.',
      ICloudAccountStatus.noAccount => 'Sign in to iCloud on this device.',
      ICloudAccountStatus.restricted =>
        'iCloud access is restricted on this device.',
      ICloudAccountStatus.temporarilyUnavailable =>
        'iCloud is temporarily unavailable.',
      ICloudAccountStatus.couldNotDetermine =>
        'Could not determine the iCloud account status.',
      ICloudAccountStatus.unsupported =>
        'iCloud sync is not supported on this platform.',
    };
  }

  String _details(ICloudSyncStatus? status) {
    if (status == null) {
      return 'Try refreshing again.';
    }

    if (!status.isAvailable) {
      return switch (status.accountStatus) {
        ICloudAccountStatus.noAccount =>
          'CloudKit private database access requires an iCloud account signed in on the device.',
        ICloudAccountStatus.restricted =>
          'Parental Controls or device management is blocking iCloud account access.',
        ICloudAccountStatus.temporarilyUnavailable =>
          'Try again after iCloud finishes becoming available on this device.',
        ICloudAccountStatus.couldNotDetermine =>
          'The app could not confirm CloudKit access right now.',
        ICloudAccountStatus.unsupported =>
          'This app build only supports CloudKit sync on iPhone and iPad.',
        ICloudAccountStatus.available => '',
      };
    }

    final modifiedAt = status.remoteModifiedAt == null
        ? 'No upload yet'
        : _formatDateTime(status.remoteModifiedAt!);
    final deviceName = status.deviceName;
    final source = deviceName == null || deviceName.isEmpty
        ? modifiedAt
        : '$modifiedAt from $deviceName';
    return 'Latest cloud vault: $source';
  }

  String _formatDateTime(DateTime value) {
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$month-$day $hour:$minute';
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.accountCount,
    required this.passwordEntryCount,
  });

  final int accountCount;
  final int passwordEntryCount;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.appThemeColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: _SummaryValue(label: 'Accounts', value: '$accountCount'),
            ),
            Expanded(
              child: _SummaryValue(
                label: 'Passwords',
                value: '$passwordEntryCount',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.appThemeColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            ...children,
          ],
        ),
      ),
    );
  }
}
