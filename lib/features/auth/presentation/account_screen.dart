import 'package:bubble/features/dashboard/presentation/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:bubble/core/services/platform.dart';
import 'package:bubble/core/theme/bubble_theme.dart';
import 'package:bubble/core/widgets/bubble_logo.dart';
import '../view_models/account_view_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show UserAttributes, OtpType;
export '../view_models/account_view_model.dart' show AccountStep;

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, required this.step});
  final AccountStep step;
  static void open(BuildContext context, AccountStep step) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => AccountScreen(step: step)));
  }

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  late final vm = AccountViewModel(widget.step);
  String nickname = '';
  bool checked = false;
  String email = '';
  bool working = false;
  bool resetRequested = false;
  String otp = '';
  Future<void> authenticate() async {
    if (working || !_form.currentState!.validate()) return;
    setState(() => working = true);
    final api = cloud!.auth;
    try {
      if (widget.step == AccountStep.reset) {
        if (resetRequested) {
          if (otp.trim().isEmpty ||
              _password.text.length < 8 ||
              _password.text != _confirmation.text) {
            message(
              context,
              'Enter the email code and matching passwords of 8 or more characters.',
            );
            return;
          }
          await api.verifyOTP(
            type: OtpType.recovery,
            email: email.trim(),
            token: otp.trim(),
          );
          try {
            await api.updateUser(UserAttributes(password: _password.text));
          } finally {
            await api.signOut();
          }
          if (mounted) {
            message(
              context,
              'Password updated. Sign in with your new password.',
            );
            Navigator.pop(context);
          }
          return;
        }
        await api.resetPasswordForEmail(email.trim());
        if (mounted) setState(() => resetRequested = true);
        if (mounted) {
          message(
            context,
            'Reset requested. Check your email if you have an account.',
          );
        }
        return;
      }
      if (widget.step == AccountStep.profile) {
        await api.updateUser(UserAttributes(data: {'name': nickname}));
      } else if (widget.step == AccountStep.signup) {
        final result = await api.signUp(
          email: email.trim(),
          password: _password.text,
        );
        if (!mounted) return;
        if (result.session == null) {
          message(
            context,
            'Check your inbox for a confirmation link, then sign in.',
          );
          return;
        }
        AccountScreen.open(context, AccountStep.profile);
        return;
      } else {
        await api.signInWithPassword(
          email: email.trim(),
          password: _password.text,
        );
      }
      if (mounted && signedIn) {
        final name = api.currentUser?.userMetadata?['name'];
        final displayName = name is String ? name.trim() : '';
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (_) => displayName.isEmpty
                ? const AccountScreen(step: AccountStep.profile)
                : DashboardScreen(name: displayName),
          ),
          (route) => route.isFirst,
        );
      }
    } catch (_) {
      if (mounted) {
        message(
          context,
          'Account request failed. Check your details and connection.',
        );
      }
    } finally {
      if (mounted) {
        _password.clear();
        _confirmation.clear();
        setState(() => working = false);
      }
    }
  }

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _check() {
    if (cloud != null) {
      authenticate();
      return;
    }
    FocusScope.of(context).unfocus();
    final valid = _form.currentState!.validate();
    setState(() => checked = valid);
    if (valid && widget.step == AccountStep.signup) {
      _password.clear();
      _confirmation.clear();
      AccountScreen.open(context, AccountStep.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    final login = step == AccountStep.login;
    final signup = step == AccountStep.signup;
    final profile = step == AccountStep.profile;
    final type = Theme.of(context).textTheme;
    final title = switch (step) {
      AccountStep.login => 'Welcome back',
      AccountStep.signup => 'Create an account',
      AccountStep.reset => 'Reset password',
      AccountStep.profile => 'Your profile',
    };
    return Scaffold(
      appBar: AppBar(
        backgroundColor: BubbleTheme.paper,
        foregroundColor: BubbleTheme.plum,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BubbleLogo(size: 36),
            SizedBox(width: 6),
            Text('Bubble', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Form(
                key: _form,
                onChanged: () {
                  if (checked) setState(() => checked = false);
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: type.displayMedium?.copyWith(
                        fontSize: 36,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      cloud != null
                          ? 'Use your Bubble account. Never share your password.'
                          : profile
                          ? 'Preview only. No account was created. Try a nickname to see how it looks.'
                          : 'Preview only. Use sample details. Nothing is sent or saved by Bubble.',
                      style: type.bodyLarge?.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 28),
                    if (profile)
                      TextFormField(
                        maxLength: 40,
                        onChanged: (value) => nickname = value.trim(),
                        validator: vm.name,
                        decoration: _decoration(
                          'Display name',
                          Icons.person_outline,
                        ),
                        onFieldSubmitted: (_) => _check(),
                      )
                    else
                      TextFormField(
                        onChanged: (v) => email = v,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        enableSuggestions: false,
                        textInputAction: login || signup
                            ? TextInputAction.next
                            : TextInputAction.done,
                        onFieldSubmitted: login || signup
                            ? null
                            : (_) => _check(),
                        validator: vm.email,
                        decoration: _decoration(
                          'Email address',
                          Icons.mail_outline,
                        ),
                      ),
                    if (resetRequested) ...[
                      TextFormField(
                        onChanged: (v) => otp = v,
                        decoration: _decoration('Email code', Icons.key),
                      ),
                      _SecretField(
                        label: 'New password',
                        controller: _password,
                        validator: vm.password,
                        submit: null,
                      ),
                      _SecretField(
                        label: 'Confirm password',
                        controller: _confirmation,
                        validator: (v) => vm.confirm(v, _password.text),
                        submit: _check,
                      ),
                    ],
                    if (login || signup) ...[
                      const SizedBox(height: 18),
                      _SecretField(
                        label: 'Password',
                        controller: _password,
                        validator: vm.password,
                        submit: login ? _check : null,
                      ),
                    ],
                    if (signup) ...[
                      const SizedBox(height: 18),
                      _SecretField(
                        label: 'Confirm password',
                        controller: _confirmation,
                        validator: (value) => vm.confirm(value, _password.text),
                        submit: _check,
                      ),
                    ],
                    if (login)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            _password.clear();
                            AccountScreen.open(context, AccountStep.reset);
                          },
                          child: const Text('Forgot password?'),
                        ),
                      ),
                    const SizedBox(height: 20),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 54),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: working ? null : _check,
                      child: Text(switch (step) {
                        AccountStep.login =>
                          cloud != null ? 'Sign in' : 'Check login details',
                        AccountStep.signup =>
                          cloud != null ? 'Sign up' : 'Preview profile setup',
                        AccountStep.reset =>
                          cloud != null
                              ? resetRequested
                                    ? 'Change password'
                                    : 'Request reset email'
                              : 'Check email format',
                        AccountStep.profile =>
                          cloud != null ? 'Save profile' : 'Check display name',
                      }),
                    ),
                    if (cloud == null && (login || (profile && checked)))
                      OutlinedButton.icon(
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          _password.clear();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => DashboardScreen(
                                name: profile ? nickname : '',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.dashboard_outlined),
                        label: const Text('Preview dashboard'),
                      ),
                    if (checked && !signup)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            profile
                                ? 'Hello, $nickname! ${vm.result}'
                                : vm.result,
                            style: type.bodyLarge,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        if (login) {
                          _password.clear();
                          AccountScreen.open(context, AccountStep.signup);
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      child: Text(
                        login
                            ? 'Create an account'
                            : profile
                            ? 'Back to sign up'
                            : 'Back to login',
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

InputDecoration _decoration(String label, IconData icon) => InputDecoration(
  labelText: label,
  prefixIcon: Icon(icon, color: BubbleTheme.plum),
  filled: true,
  fillColor: Colors.white,
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: Color(0xFFE5C7D2)),
  ),
);

class _SecretField extends StatefulWidget {
  const _SecretField({
    required this.label,
    required this.controller,
    required this.validator,
    required this.submit,
  });
  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final VoidCallback? submit;
  @override
  State<_SecretField> createState() => _SecretFieldState();
}

class _SecretFieldState extends State<_SecretField> {
  bool hidden = true;
  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: hidden,
    enableSuggestions: false,
    autocorrect: false,
    textInputAction: widget.submit == null
        ? TextInputAction.next
        : TextInputAction.done,
    onFieldSubmitted: widget.submit == null ? null : (_) => widget.submit!(),
    validator: widget.validator,
    decoration: _decoration(widget.label, Icons.lock_outline).copyWith(
      suffixIcon: IconButton(
        tooltip: '${hidden ? "Show" : "Hide"} ${widget.label.toLowerCase()}',
        onPressed: () => setState(() => hidden = !hidden),
        icon: Icon(
          hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
      ),
    ),
  );
}
