import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/account_service.dart';
import '../l10n/app_localizations.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({
    super.key,
    required this.service,
    required this.session,
    required this.onChanged,
    this.restoreFailed = false,
  });

  final AccountService service;
  final AccountSession? session;
  final ValueChanged<AccountSession?> onChanged;
  final bool restoreFailed;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  bool _obscure = true;
  AccountFailure? _failure;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final session = widget.session;
    if (session == null && !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      AccountSession? next;
      if (session == null) {
        next = await widget.service.authenticate(
          _email.text,
          _password.text,
          register: _register,
        );
        TextInput.finishAutofillContext();
      } else {
        await widget.service.signOut(session);
      }
      if (!mounted) return;
      widget.onChanged(next);
      Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(
          () => _failure = error is AccountFailure
              ? error
              : AccountFailure.unavailable,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final session = widget.session;
    final title = session != null
        ? l10n.account
        : _register
        ? l10n.register
        : l10n.signIn;
    if (widget.service.origin == null) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.accountNotConfigured),
        ),
      );
    }
    final message = switch (_failure) {
      AccountFailure.credentials => l10n.incorrectCredentials,
      AccountFailure.registration => l10n.registrationFailed,
      AccountFailure.emailInUse => l10n.emailInUse,
      AccountFailure.expired => l10n.sessionExpired,
      AccountFailure.rateLimited => l10n.tooManyAttempts,
      AccountFailure.storage => l10n.accountStorageFailed,
      AccountFailure.configuration => l10n.accountNotConfigured,
      AccountFailure.unavailable => l10n.accountUnavailable,
      null => null,
    };
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: AutofillGroup(
                  onDisposeAction: AutofillContextAction.cancel,
                  child: Form(
                    key: _form,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (session != null) ...[
                          Text(
                            session.email,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                        ],
                        Text(
                          session != null
                              ? l10n.accountProgressHint
                              : l10n.guestProgressHint,
                        ),
                        if (widget.restoreFailed && session == null) ...[
                          const SizedBox(height: 12),
                          Text(l10n.restoreAccountFailed),
                        ],
                        if (session == null) ...[
                          const SizedBox(height: 24),
                          TextFormField(
                            controller: _email,
                            enabled: !_busy,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            autocorrect: false,
                            decoration: InputDecoration(labelText: l10n.email),
                            validator: (value) {
                              final email = value?.trim() ?? '';
                              return email.length <= 150 &&
                                      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                          .hasMatch(email)
                                  ? null
                                  : l10n.invalidEmail;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _password,
                            enabled: !_busy,
                            obscureText: _obscure,
                            autocorrect: false,
                            enableSuggestions: false,
                            autofillHints: [
                              _register
                                  ? AutofillHints.newPassword
                                  : AutofillHints.password,
                            ],
                            onFieldSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              labelText: l10n.password,
                              suffixIcon: IconButton(
                                tooltip: _obscure
                                    ? l10n.showPassword
                                    : l10n.hidePassword,
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                              ),
                            ),
                            validator: (value) {
                              final length = (value ?? '').runes.length;
                              if (_register && (length < 8 || length > 128)) {
                                return l10n.registrationPassword;
                              }
                              return length == 0 ? l10n.enterPassword : null;
                            },
                          ),
                        ],
                        const SizedBox(height: 24),
                        if (message != null) ...[
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              message,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        FilledButton(
                          onPressed: _busy ? null : _submit,
                          child: _busy
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(session != null ? l10n.signOut : title),
                        ),
                        if (session == null)
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _register = !_register;
                                    _failure = null;
                                    _password.clear();
                                    _obscure = true;
                                  }),
                            child: Text(
                              _register
                                  ? l10n.useExistingAccount
                                  : l10n.openRegistration,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
