enum AccountStep { login, signup, reset, profile }

class AccountViewModel {
  const AccountViewModel(this.step);
  final AccountStep step;

  String? email(String? input) {
    final address = input?.trim() ?? '';
    if (!RegExp(r'^[^@\s]+@[^@\s.]+(?:\.[^@\s.]+)+$').hasMatch(address)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? password(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter a password.';
    if (step == AccountStep.signup && value.length < 8) {
      return 'Use at least 8 characters.';
    }
    return null;
  }

  String? confirm(String? value, String original) =>
      value == null || value.isEmpty || value != original
      ? 'Passwords must match.'
      : null;

  String? name(String? value) =>
      (value ?? '').trim().isEmpty ? 'Enter a display name.' : null;

  String get result => switch (step) {
    AccountStep.login =>
      'Format looks good. Sign-in is unavailable in this preview.',
    AccountStep.signup => 'Details checked. No account was created.',
    AccountStep.reset => 'Email format checked. No reset link was sent.',
    AccountStep.profile => 'Display name checked. No profile was saved.',
  };
}
