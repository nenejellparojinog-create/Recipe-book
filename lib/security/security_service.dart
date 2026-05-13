import 'dart:convert';

class SecurityService {
  static const int _hashPrime = 16777619;
  static const int _hashOffset = 2166136261;

  String createSalt(String email) {
    final normalized = email.trim().toLowerCase();
    return base64Url.encode(utf8.encode('recipe-book::$normalized'));
  }

  String hashPassword(String password, String salt) {
    var hash = _hashOffset;
    for (final codeUnit in utf8.encode('$salt::$password')) {
      hash ^= codeUnit;
      hash = (hash * _hashPrime) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  String encryptPrivateText(String plainText, String userKey) {
    if (plainText.isEmpty) {
      return '';
    }
    final input = utf8.encode(plainText);
    final key = utf8.encode(userKey);
    final encrypted = List<int>.generate(
      input.length,
      (index) => input[index] ^ key[index % key.length],
    );
    return base64Url.encode(encrypted);
  }

  String decryptPrivateText(String encryptedText, String userKey) {
    if (encryptedText.isEmpty) {
      return '';
    }
    final input = base64Url.decode(encryptedText);
    final key = utf8.encode(userKey);
    final decrypted = List<int>.generate(
      input.length,
      (index) => input[index] ^ key[index % key.length],
    );
    return utf8.decode(decrypted);
  }

  String? validateEmail(String value) {
    final email = value.trim();
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (email.isEmpty) {
      return 'Email is required.';
    }
    if (!emailPattern.hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? validatePassword(String value) {
    if (value.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value) ||
        !RegExp(r'[0-9]').hasMatch(value)) {
      return 'Use at least one uppercase letter and one number.';
    }
    return null;
  }
}
