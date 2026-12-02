import 'package:flutter/material.dart';
import '../controllers/app_preferences_controller.dart';
import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../widgets/app_bar_controls.dart';

/// Clean Login & Register workflow with the Sugarcane Leaf Doctor app icon,
/// offline-first local account persistence, and automatic cloud sync when online.
class AuthScreen extends StatefulWidget {
  final AppPreferencesController preferences;
  final AuthService authService;

  const AuthScreen({
    super.key,
    required this.preferences,
    required this.authService,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _identifierController = TextEditingController();
  final _villageController = TextEditingController();
  final _farmAcresController = TextEditingController(text: '2.0');
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _identifierController.dispose();
    _villageController.dispose();
    _farmAcresController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    FocusScope.of(context).unfocus();
    setState(() => _errorMessage = null);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _submitting = true);
    try {
      final result = _isRegisterMode
          ? await widget.authService.register(
              fullName: _nameController.text,
              identifier: _identifierController.text,
              password: _passwordController.text,
              confirmPassword: _confirmPasswordController.text,
              village: _villageController.text,
              farmAreaAcres:
                  double.tryParse(_farmAcresController.text.trim()) ?? 1.0,
            )
          : await widget.authService.login(
              identifier: _identifierController.text,
              password: _passwordController.text,
            );

      if (!mounted) return;
      if (!result.isSuccess) {
        setState(() {
          _errorMessage = _localizeAuthError(result.error, l10n);
        });
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  String _localizeAuthError(AuthErrorCode? code, AppLocalizations l10n) {
    switch (code) {
      case AuthErrorCode.invalidName:
        return l10n.authErrorInvalidName;
      case AuthErrorCode.invalidIdentifier:
        return l10n.authErrorInvalidIdentifier;
      case AuthErrorCode.weakPassword:
        return l10n.authErrorWeakPassword;
      case AuthErrorCode.passwordMismatch:
        return l10n.authErrorPasswordMismatch;
      case AuthErrorCode.accountAlreadyExists:
        return l10n.authErrorAccountExists;
      case AuthErrorCode.invalidCredentials:
      case null:
        return l10n.authErrorInvalidCredentials;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          AppBarControls(preferences: widget.preferences),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: scheme.primary.withValues(alpha: 0.28),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.asset(
                            'assets/images/app_icon.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _isRegisterMode
                          ? l10n.authRegisterTitle
                          : l10n.authLoginTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.authSubtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).hintColor,
                            fontSize: 14.5,
                          ),
                    ),
                    const SizedBox(height: 20),
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment<bool>(
                          value: false,
                          label: Text(l10n.authLoginTab),
                          icon: const Icon(Icons.login_rounded, size: 18),
                        ),
                        ButtonSegment<bool>(
                          value: true,
                          label: Text(l10n.authRegisterTab),
                          icon: const Icon(Icons.person_add_rounded, size: 18),
                        ),
                      ],
                      selected: {_isRegisterMode},
                      onSelectionChanged: (selection) {
                        setState(() {
                          _isRegisterMode = selection.first;
                          _errorMessage = null;
                        });
                      },
                    ),
                    const SizedBox(height: 18),
                    if (_isRegisterMode) ...[
                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.authFullNameLabel,
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                        ),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? l10n.authErrorInvalidName
                            : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _identifierController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.authIdentifierLabel,
                        hintText: l10n.authIdentifierHint,
                        prefixIcon: const Icon(Icons.phone_android_rounded),
                      ),
                      validator: (v) => (v == null || v.trim().length < 5)
                          ? l10n.authErrorInvalidIdentifier
                          : null,
                    ),
                    const SizedBox(height: 12),
                    if (_isRegisterMode) ...[
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              controller: _villageController,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: l10n.authVillageLabel,
                                prefixIcon:
                                    const Icon(Icons.location_on_outlined),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _farmAcresController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: l10n.authFarmAcresLabel,
                                prefixIcon:
                                    const Icon(Icons.landscape_outlined),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: _isRegisterMode
                          ? TextInputAction.next
                          : TextInputAction.done,
                      onFieldSubmitted:
                          _isRegisterMode ? null : (_) => _submit(l10n),
                      decoration: InputDecoration(
                        labelText: l10n.authPasswordLabel,
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? l10n.authErrorWeakPassword
                          : null,
                    ),
                    if (_isRegisterMode) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(l10n),
                        decoration: InputDecoration(
                          labelText: l10n.authConfirmPasswordLabel,
                          prefixIcon: const Icon(Icons.verified_user_outlined),
                        ),
                        validator: (v) => v != _passwordController.text
                            ? l10n.authErrorPasswordMismatch
                            : null,
                      ),
                    ],
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.error.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: scheme.error.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              color: scheme.error,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: TextStyle(
                                  color: scheme.error,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _submitting ? null : () => _submit(l10n),
                      icon: _submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              _isRegisterMode
                                  ? Icons.how_to_reg_rounded
                                  : Icons.login_rounded,
                            ),
                      label: Text(
                        _isRegisterMode
                            ? l10n.authRegisterAction
                            : l10n.authLoginAction,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Theme.of(context).dividerColor,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.offline_pin_rounded,
                            color: scheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.authOfflineNote,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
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
}
