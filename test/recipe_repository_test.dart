import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_book/data/recipe_repository.dart';
import 'package:recipe_book/models/recipe.dart';
import 'package:recipe_book/security/security_service.dart';

void main() {
  group('RecipeRepository', () {
    test('signs in demo user and stores user recipes', () {
      final repository = RecipeRepository(SecurityService());

      final user = repository.signIn(
        email: 'chef@example.com',
        password: 'Recipe123',
      );

      expect(user, isNotNull);
      expect(repository.recipesFor(user!.email), isNotEmpty);
    });

    test('encrypts and restores private recipe notes', () {
      final repository = RecipeRepository(SecurityService());
      final user = repository.register(
        email: 'student@example.com',
        password: 'Recipe123',
      );

      repository.addRecipe(
        ownerEmail: user.email,
        title: 'Tinola',
        ingredients: const ['Chicken', 'Ginger', 'Papaya'],
        steps: 'Simmer everything until tender.',
        mealType: MealType.dinner,
        minutes: 45,
        isPrivate: true,
        privateNote: 'Add malunggay last.',
      );

      final recipe = repository.recipesFor(user.email).single;

      expect(recipe.encryptedNote, isNot('Add malunggay last.'));
      expect(repository.privateNoteFor(recipe, user), 'Add malunggay last.');
    });
  });
}
