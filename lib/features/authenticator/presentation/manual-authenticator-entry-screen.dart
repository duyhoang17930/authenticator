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
  final _base32Service = Base32Service();

  TotpAlgorithm _algorithm = TotpAlgorithm.sha1;
  int _digits = 6;
  int _period = 30;
  bool _showAdvanced = false;

  @override
  void initState() {
    super.initState();
    final draft = widget.initialDraft;
    if (draft == null) return;

    _issuerController.text = draft.issuer;
    _accountController.text = draft.accountName;
    _secretController.text = draft.normalizedSecret;
    _algorithm = draft.algorithm;
    _digits = draft.digits;
    _period = draft.period;
    _showAdvanced =
        _algorithm != TotpAlgorithm.sha1 || _digits != 6 || _period != 30;
  }

  @override
  void dispose() {
    _issuerController.dispose();
    _accountController.dispose();
    _secretController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          widget.isEditing
              ? 'Edit authenticator account'
              : 'Add authenticator account',
        ),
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
                    _buildTextField(
                      controller: _issuerController,
                      label: 'Service name',
                      hint: 'ex: Google',
                      validator: (value) {
                        return value == null || value.trim().isEmpty
                            ? 'Service name is required.'
                            : null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _buildTextField(
                      controller: _accountController,
                      label: 'Account name',
                      hint: 'ex: user@example.com',
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _buildTextField(
                      controller: _secretController,
                      label: 'Setup key',
                      hint: 'Base32 secret',
                      autocorrect: false,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Setup key is required.';
                        }
                        final normalized = _base32Service.normalize(value);
                        return _base32Service.isValid(normalized)
                            ? null
                            : 'Setup key is not valid Base32.';
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Advanced options'),
                      trailing: Icon(
                        _showAdvanced
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                      ),
                      onTap: () =>
                          setState(() => _showAdvanced = !_showAdvanced),
                    ),
                    if (_showAdvanced) ...[
                      _buildDropdownCard<TotpAlgorithm>(
                        label: 'Algorithm',
                        value: _algorithm,
                        items: TotpAlgorithm.values,
                        labelBuilder: (value) => value.label,
                        onChanged: (value) =>
                            setState(() => _algorithm = value),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _buildDropdownCard<int>(
                        label: 'Digits',
                        value: _digits,
                        items: const [6, 8],
                        labelBuilder: (value) => value.toString(),
                        onChanged: (value) => setState(() => _digits = value),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _buildDropdownCard<int>(
                        label: 'Period',
                        value: _period,
                        items: const [30, 60],
                        labelBuilder: (value) => '$value sec',
                        onChanged: (value) => setState(() => _period = value),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xxl),
                    AppPrimaryButton(
                      label: widget.isEditing
                          ? 'Review changes'
                          : 'Review account',
                      trailingIcon: Icons.arrow_forward_rounded,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    bool autocorrect = true,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      autocorrect: autocorrect,
      decoration: InputDecoration(labelText: label, hintText: hint),
      onChanged: (value) {
        if (controller != _secretController) return;

        final normalized = _base32Service.normalize(value);
        if (normalized == value) return;

        controller.value = TextEditingValue(
          text: normalized,
          selection: TextSelection.collapsed(offset: normalized.length),
        );
      },
    );
  }

  Widget _buildDropdownCard<T>({
    required String label,
    required T value,
    required List<T> items,
    required String Function(T value) labelBuilder,
    required ValueChanged<T> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text(labelBuilder(item)),
            ),
          )
          .toList(),
      onChanged: (newValue) {
        if (newValue != null) onChanged(newValue);
      },
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final draft = AuthenticatorAccountDraft(
      id: widget.initialDraft?.id,
      issuer: _issuerController.text.trim(),
      accountName: _accountController.text.trim(),
      secret: _base32Service.normalize(_secretController.text),
      algorithm: _algorithm,
      digits: _digits,
      period: _period,
      iconKey: normalizeAuthenticatorIconKey(_issuerController.text),
    );

    final savedDraft = await Navigator.of(context)
        .push<AuthenticatorAccountDraft>(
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
