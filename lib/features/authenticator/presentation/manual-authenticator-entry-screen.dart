import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/widgets/app_primary_button.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/data/models/totp-algorithm.dart';
import 'package:authenticator/features/authenticator/presentation/authenticator-account-preview-screen.dart';
import 'package:authenticator/services/base32-service.dart';
import 'package:flutter/material.dart';

class ManualAuthenticatorEntryScreen extends StatefulWidget {
  const ManualAuthenticatorEntryScreen({this.initialDraft, super.key});

  final AuthenticatorAccountDraft? initialDraft;

  bool get isEditing => initialDraft != null;

  @override
  State<ManualAuthenticatorEntryScreen> createState() =>
      _ManualAuthenticatorEntryScreenState();
}

class _ManualAuthenticatorEntryScreenState
    extends State<ManualAuthenticatorEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _issuerController = TextEditingController();
  final _accountController = TextEditingController();
  final _secretController = TextEditingController();
  final _backupCodesController = TextEditingController();
  final _base32Service = Base32Service();

  TotpAlgorithm _algorithm = TotpAlgorithm.sha1;
  int _digits = 6;
  int _period = 30;

  @override
  void initState() {
    super.initState();
    final draft = widget.initialDraft;
    if (draft == null) return;

    _issuerController.text = draft.issuer;
    _accountController.text = draft.accountName;
    _secretController.text = draft.normalizedSecret;
    _backupCodesController.text = draft.backupCodes;
    _algorithm = draft.algorithm;
    _digits = draft.digits;
    _period = draft.period;
  }

  @override
  void dispose() {
    _issuerController.dispose();
    _accountController.dispose();
    _secretController.dispose();
    _backupCodesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.isEditing;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit manually' : 'Enter manually'),
      ),
      body: SafeArea(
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
                    Text('General', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.normal)),
                    const SizedBox(height: AppSpacing.md),
                    _FormCard(
                      children: [
                        _ServiceField(
                          controller: _issuerController,
                          onChanged: (_) => setState(() {}),
                        ),
                        _FormDivider(),
                        _FormTextField(
                          controller: _accountController,
                          label: 'Account name',
                          isRequired: true,
                          hint: 'ex: user@example.com',
                          onChanged: (_) => setState(() {}),
                          validator: (value) => value == null || value.trim().isEmpty ? 'Account name is required' : null,
                        ),
                        _FormDivider(),
                        _FormTextField(
                          controller: _secretController,
                          label: 'Secret key',
                          isRequired: true,
                          hint: 'ex: MHKHSU37...',
                          onChanged: (value) {
                            setState(() {});
                            final normalized = _base32Service.normalize(value);
                            if (normalized == value) return;
                            _secretController.value = TextEditingValue(
                              text: normalized,
                              selection: TextSelection.collapsed(offset: normalized.length),
                            );
                          },
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) return 'Secret key is required.';
                            return _base32Service.isValid(_base32Service.normalize(value)) ? null : 'Invalid Base32 secret.';
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text('Backup codes (Optional)', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.normal)),
                    const SizedBox(height: AppSpacing.md),
                    _FormCard(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                          child: TextFormField(
                            controller: _backupCodesController,
                            maxLines: 5,
                            decoration: const InputDecoration(
                              hintText: 'ex:\n1. 617 689\n2. 881 912\n3. ...',
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: AppPrimaryButton(
            label: isEditing ? 'Save' : 'Add',
            onPressed: _submit, // Always enabled, validation handles empty state
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final draft = AuthenticatorAccountDraft(
      id: widget.initialDraft?.id,
      issuer: _issuerController.text.trim(),
      accountName: _accountController.text.trim(),
      secret: _base32Service.normalize(_secretController.text),
      backupCodes: _backupCodesController.text.trim(),
      algorithm: _algorithm,
      digits: _digits,
      period: _period,
      iconKey: normalizeAuthenticatorIconKey(_issuerController.text),
    );

    final savedDraft = await Navigator.of(context).push<AuthenticatorAccountDraft>(
      MaterialPageRoute(
        builder: (_) => AuthenticatorAccountPreviewScreen(
          draft: draft,
          saveLabel: widget.isEditing ? 'Save changes' : 'Save account',
        ),
      ),
    );
    if (savedDraft != null && mounted) {
      Navigator.of(context).pop(savedDraft);
    }
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

class _FormDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, color: AppColors.separator);
  }
}

class _ServiceField extends StatelessWidget {
  const _ServiceField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.surfaceSoft,
            foregroundColor: AppColors.textPrimary,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Center(child: Icon(Icons.key_rounded, size: 24)),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.surface),
                    padding: const EdgeInsets.all(2),
                    child: const CircleAvatar(
                      radius: 8,
                      backgroundColor: AppColors.bluePrimary,
                      child: Icon(Icons.add, size: 12, color: AppColors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextFormField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                label: RichText(
                  text: const TextSpan(
                    text: 'Service name',
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
                    children: [
                      TextSpan(
                        text: '*',
                        style: TextStyle(color: AppColors.red),
                      ),
                    ],
                  ),
                ),
                hintText: 'ex: Google',
                border: InputBorder.none,
                isDense: true,
                floatingLabelBehavior: FloatingLabelBehavior.always,
              ),
              validator: (value) => value == null || value.trim().isEmpty ? 'Service name required.' : null,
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
    this.onChanged,
    this.isRequired = false,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: TextFormField(
        controller: controller,
        validator: validator,
        onChanged: onChanged,
        decoration: InputDecoration(
          label: isRequired
              ? RichText(
                  text: TextSpan(
                    text: label,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
                    children: const [
                      TextSpan(
                        text: '*',
                        style: TextStyle(color: AppColors.red),
                      ),
                    ],
                  ),
                )
              : Text(label),
          hintText: hint,
          border: InputBorder.none,
          isDense: true,
          floatingLabelBehavior: FloatingLabelBehavior.always,
        ),
      ),
    );
  }
}
