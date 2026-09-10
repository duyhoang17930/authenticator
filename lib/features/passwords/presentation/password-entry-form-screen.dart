import 'dart:async';

import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/constants/bundled_icons.dart';
import 'package:authenticator/core/widgets/app_primary_button.dart';
import 'package:authenticator/core/widgets/favicon_icon.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/data/models/password-entry-draft.dart';
import 'package:authenticator/features/passwords/presentation/password-generator-sheet.dart';
import 'package:flutter/material.dart';

class PasswordEntryFormScreen extends StatefulWidget {
  const PasswordEntryFormScreen({
    this.initialDraft,
    this.initialServiceName = '',
    this.initialUrl = '',
    super.key,
  });

  final PasswordEntryDraft? initialDraft;
  final String initialServiceName;
  final String initialUrl;

  bool get isEditing => initialDraft != null;

  @override
  State<PasswordEntryFormScreen> createState() =>
      _PasswordEntryFormScreenState();
}

class _PasswordEntryFormScreenState extends State<PasswordEntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _serviceController;
  late final TextEditingController _urlController;
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _notesController = TextEditingController();

  Timer? _urlDebounce;

  @override
  void initState() {
    super.initState();
    final draft = widget.initialDraft;
    _serviceController = TextEditingController(
      text: draft?.serviceName ?? widget.initialServiceName,
    );
    _urlController = TextEditingController(
      text: draft?.url ?? widget.initialUrl,
    );
    _usernameController.text = draft?.username ?? '';
    _passwordController.text = draft?.password ?? '';
    _notesController.text = draft?.notes ?? '';
  }

  void _onUrlChanged(String value) {
    _urlDebounce?.cancel();

    final rawUrl = value.trim();
    if (rawUrl.isEmpty) {
      if (mounted) setState(() {});
      return;
    }

    final url = rawUrl.contains('://') ? rawUrl : 'https://$rawUrl';
    final uri = Uri.tryParse(url);
    final host = uri?.host ?? '';

    // If the typed URL has a domain we already bundled, show it instantly
    if (kBundledIconDomains.contains(host)) {
      if (mounted) setState(() {});
    } else {
      // Otherwise, wait 500ms before triggering a potential network fetch
      _urlDebounce = Timer(const Duration(milliseconds: 500), () {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _urlDebounce?.cancel();
    _serviceController.dispose();
    _urlController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isValid = _serviceController.text.trim().isNotEmpty;
    final themeColors = context.appThemeColors;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(widget.isEditing ? 'Edit password' : 'Add password'),
      ),
      body: SafeArea(
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'General',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _FormCard(
                        children: [
                          _ServiceField(
                            controller: _serviceController,
                            urlController: _urlController,
                            onChanged: (_) => setState(() {}),
                          ),
                          _FormDivider(),
                          _FormTextField(
                            controller: _urlController,
                            label: 'URL',
                            hint: 'ex: https://google.com',
                            keyboardType: TextInputType.url,
                            validator: _validateUrl,
                            onChanged: _onUrlChanged,
                          ),
                          _FormDivider(),
                          _FormTextField(
                            controller: _usernameController,
                            label: 'Account name',
                            hint: 'ex: user@example.com',
                          ),
                          _FormDivider(),
                          _FormTextField(
                            controller: _passwordController,
                            label: 'Password',
                            hint: 'Your password',
                            obscureText: true,
                            trailing: IconButton(
                              onPressed: _openPasswordGenerator,
                              icon: const Icon(
                                Icons.auto_awesome_rounded,
                                color: AppColors.bluePrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        'Notes',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        decoration: BoxDecoration(
                          color: themeColors.surface,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.all(20),
                        child: TextFormField(
                          controller: _notesController,
                          minLines: 6,
                          maxLines: 8,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Enter your notes here',
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      AppPrimaryButton(
                        label: widget.isEditing ? 'Save' : 'Add',
                        onPressed: isValid ? _submit : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validateUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    final normalized = _normalizeUrl(trimmed);
    final uri = Uri.tryParse(normalized);
    if (uri == null || uri.scheme.isEmpty || uri.host.isEmpty) {
      return 'Enter a valid URL.';
    }

    return null;
  }

  String _normalizeUrl(String value) {
    if (value.contains('://')) return value;
    return 'https://$value';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordController.text.trim().isEmpty) {
      final shouldContinue = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Save without password?'),
            content: const Text('This entry does not include a password yet.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Continue'),
              ),
            ],
          );
        },
      );
      if (shouldContinue != true || !mounted) return;
    }

    final serviceName = _serviceController.text.trim();
    final url = _urlController.text.trim();

    Navigator.of(context).pop(
      PasswordEntryDraft(
        id: widget.initialDraft?.id,
        iconKey: normalizeAuthenticatorIconKey(serviceName),
        serviceName: serviceName,
        url: url.isEmpty ? '' : _normalizeUrl(url),
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        notes: _notesController.text.trim(),
      ),
    );
  }

  Future<void> _openPasswordGenerator() async {
    final password = await showPasswordGeneratorSheet(context);
    if (!mounted || password == null) return;

    setState(() {
      _passwordController.text = password;
    });
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.appThemeColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(children: children),
    );
  }
}

class _FormDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, color: context.appThemeColors.separator);
  }
}

class _ServiceField extends StatelessWidget {
  const _ServiceField({
    required this.controller,
    required this.urlController,
    required this.onChanged,
  });

  final TextEditingController controller;
  final TextEditingController urlController;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final rawUrl = urlController.text.trim();
    final url = rawUrl.isEmpty
        ? ''
        : (rawUrl.contains('://') ? rawUrl : 'https://$rawUrl');

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          FaviconIcon(
            url: url,
            label: controller.text.trim(),
            size: 48,
            borderRadius: 12,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextFormField(
              controller: controller,
              onChanged: onChanged,
              decoration: const InputDecoration(
                labelText: 'Service name',
                hintText: 'ex: Google',
                border: InputBorder.none,
              ),
              validator: (value) {
                return value == null || value.trim().isEmpty
                    ? 'Service name is required.'
                    : null;
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FormTextField extends StatelessWidget {
  const _FormTextField({
    required this.controller,
    required this.label,
    required this.hint,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.trailing,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? trailing;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        obscureText: obscureText,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: InputBorder.none,
          suffixIcon: trailing,
        ),
      ),
    );
  }
}
