import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/features/settings/app_icon_service.dart';
import 'package:authenticator/features/settings/settings-local-store.dart';
import 'package:flutter/material.dart';

class AppIconSelectionScreen extends StatefulWidget {
  const AppIconSelectionScreen({super.key});

  @override
  State<AppIconSelectionScreen> createState() => _AppIconSelectionScreenState();
}

class _AppIconSelectionScreenState extends State<AppIconSelectionScreen> {
  final AppIconService _appIconService = AppIconService();
  final SettingsLocalStore _settingsStore = SettingsLocalStore();

  late Future<_AppIconState> _stateFuture;

  static const _options = [
    _AppIconOption(
      id: 'default',
      label: 'Default',
      alternateIconName: null,
      backgroundColor: AppColors.blackButton,
      icon: Icons.shield_outlined,
    ),
    _AppIconOption(
      id: 'sky',
      label: 'Sky',
      alternateIconName: 'AppIconSky',
      backgroundColor: AppColors.bluePrimary,
      icon: Icons.cloud_outlined,
    ),
    _AppIconOption(
      id: 'sunrise',
      label: 'Sunrise',
      alternateIconName: 'AppIconSunrise',
      backgroundColor: AppColors.orange,
      icon: Icons.wb_sunny_outlined,
    ),
    _AppIconOption(
      id: 'mint',
      label: 'Mint',
      alternateIconName: 'AppIconMint',
      backgroundColor: AppColors.turquoise,
      icon: Icons.lock_outline_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _stateFuture = _loadState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
        title: const Text('App icon'),
      ),
      body: SafeArea(
        child: FutureBuilder<_AppIconState>(
          future: _stateFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }

            final state =
                snapshot.data ??
                const _AppIconState(
                  selectedOptionId: 'default',
                  supportsAlternateIcons: false,
                );

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose an app icon',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        state.supportsAlternateIcons
                            ? 'Select the icon you want to show on the home screen.'
                            : 'Alternate icons need native iOS icon assets before switching becomes available. The architecture is ready and the default icon still works everywhere.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _options.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              childAspectRatio: 0.95,
                            ),
                        itemBuilder: (context, index) {
                          final option = _options[index];
                          final isSelected =
                              option.id == state.selectedOptionId;
                          final isEnabled =
                              state.supportsAlternateIcons ||
                              option.alternateIconName == null;

                          return _AppIconOptionCard(
                            option: option,
                            isSelected: isSelected,
                            isEnabled: isEnabled,
                            onTap: () =>
                                _selectOption(option, isEnabled: isEnabled),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<_AppIconState> _loadState() async {
    final supportsAlternateIcons = await _appIconService
        .supportsAlternateIcons();
    final currentAlternateIconName = await _appIconService
        .getAlternateIconName();
    final savedOptionId = await _settingsStore.getSelectedAppIconId();
    _AppIconOption? selectedOption;
    for (final option in _options) {
      if (option.alternateIconName == currentAlternateIconName) {
        selectedOption = option;
        break;
      }
    }

    return _AppIconState(
      selectedOptionId: supportsAlternateIcons
          ? selectedOption?.id ?? savedOptionId
          : 'default',
      supportsAlternateIcons: supportsAlternateIcons,
    );
  }

  Future<void> _selectOption(
    _AppIconOption option, {
    required bool isEnabled,
  }) async {
    if (!isEnabled) {
      _showMessage(
        'Alternate icon assets are not configured on this platform yet.',
      );
      return;
    }

    try {
      await _appIconService.setAlternateIconName(option.alternateIconName);
      await _settingsStore.setSelectedAppIconId(option.id);
      if (!mounted) return;

      setState(() {
        _stateFuture = _loadState();
      });
      _showMessage('${option.label} icon selected.');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Could not change the app icon right now.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _AppIconOptionCard extends StatelessWidget {
  const _AppIconOptionCard({
    required this.option,
    required this.isSelected,
    required this.isEnabled,
    required this.onTap,
  });

  final _AppIconOption option;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isEnabled ? 1 : 0.65,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: context.appThemeColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected
                  ? AppColors.bluePrimary
                  : context.appThemeColors.separator,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: option.backgroundColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(option.icon, color: AppColors.white, size: 34),
              ),
              const Spacer(),
              Text(option.label, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                isEnabled
                    ? (isSelected ? 'Current icon' : 'Tap to apply')
                    : 'Needs native asset config',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppIconState {
  const _AppIconState({
    required this.selectedOptionId,
    required this.supportsAlternateIcons,
  });

  final String selectedOptionId;
  final bool supportsAlternateIcons;
}

class _AppIconOption {
  const _AppIconOption({
    required this.id,
    required this.label,
    required this.alternateIconName,
    required this.backgroundColor,
    required this.icon,
  });

  final String id;
  final String label;
  final String? alternateIconName;
  final Color backgroundColor;
  final IconData icon;
}
