import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_book/security/security_service.dart';

void main() {
  group('SecurityService', () {
    test('hashes passwords with a salt', () {
      final service = SecurityService();
      final salt = service.createSalt('chef@example.com');

      final hash = service.hashPassword('Recipe123', salt);

      expect(hash, isNot('Recipe123'));
      expect(hash, service.hashPassword('Recipe123', salt));
    });

    test('encrypts and decrypts private recipe notes', () {
      final service = SecurityService();
      const key = 'user-secret';
      const note = 'Family ingredient ratio';

      final encrypted = service.encryptPrivateText(note, key);
      final decrypted = service.decryptPrivateText(encrypted, key);

      expect(encrypted, isNot(note));
      expect(decrypted, note);
    });

    test('validates email and password values', () {
      final service = SecurityService();

      expect(service.validateEmail('chef@example.com'), isNull);
      expect(service.validateEmail('chef'), isNotNull);
      expect(service.validatePassword('Recipe123'), isNull);
      expect(service.validatePassword('weak'), isNotNull);
    });
  });
}
