/// Shared form-validation logic used across features.
class Validators {
  const Validators._();

  /// Saudi local mobile format: starts with `05` or `5`, e.g.
  /// `0512345678` / `512345678`.
  static final RegExp _saudiPhoneRegExp = RegExp(r'^(05|5)\d{8}$');

  /// Digits in a verification code (the pin field and the cubit agree on it).
  static const int otpLength = 6;

  static bool isCompleteOtp(String value) =>
      value.length == otpLength && int.tryParse(value) != null;

  static bool isValidSaudiPhone(String value) =>
      _saudiPhoneRegExp.hasMatch(value);

  /// The format the backend expects: always starts with `5`, the leading
  /// `0` dropped, e.g. `0512345678` / `512345678` -> `512345678`.
  static String toApiSaudiFormat(String localPhone) {
    return localPhone.startsWith('0') ? localPhone.substring(1) : localPhone;
  }
}
