import '../models/recipe.dart';
import '../security/security_service.dart';

class AppUser {
  const AppUser({
    required this.email,
    required this.salt,
    required this.passwordHash,
  });

  final String email;
  final String salt;
  final String passwordHash;
}

class RecipeRepository {
  RecipeRepository(this._securityService) {
    register(
      email: 'chef@example.com',
      password: 'Recipe123',
    );
    addRecipe(
      ownerEmail: 'chef@example.com',
      title: 'Garlic Butter Chicken',
      ingredients: const ['Chicken breast', 'Garlic', 'Butter', 'Parsley'],
      steps: 'Sear chicken, add garlic butter, then simmer until tender.',
      mealType: MealType.dinner,
      minutes: 35,
      isPrivate: false,
      privateNote: '',
    );
    addRecipe(
      ownerEmail: 'chef@example.com',
      title: 'Family Mango Float',
      ingredients: const ['Mangoes', 'Cream', 'Graham crackers'],
      steps: 'Layer chilled cream, crackers, and mangoes. Freeze overnight.',
      mealType: MealType.dessert,
      minutes: 25,
      isPrivate: true,
      privateNote: 'Use Lola Tessie sauce ratio: 2 cream to 1 condensed milk.',
    );
  }

  final SecurityService _securityService;
  final Map<String, AppUser> _users = {};
  final List<Recipe> _recipes = [];

  AppUser? getUser(String email) => _users[email.trim().toLowerCase()];

  AppUser register({
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final salt = _securityService.createSalt(normalizedEmail);
    final user = AppUser(
      email: normalizedEmail,
      salt: salt,
      passwordHash: _securityService.hashPassword(password, salt),
    );
    _users[normalizedEmail] = user;
    return user;
  }

  AppUser? signIn({
    required String email,
    required String password,
  }) {
    final user = getUser(email);
    if (user == null) {
      return null;
    }
    final passwordHash = _securityService.hashPassword(password, user.salt);
    return passwordHash == user.passwordHash ? user : null;
  }

  List<Recipe> recipesFor(String ownerEmail) {
    final normalizedEmail = ownerEmail.trim().toLowerCase();
    return List.unmodifiable(
      _recipes.where((recipe) => recipe.ownerEmail == normalizedEmail),
    );
  }

  void addRecipe({
    required String ownerEmail,
    required String title,
    required List<String> ingredients,
    required String steps,
    required MealType mealType,
    required int minutes,
    required bool isPrivate,
    required String privateNote,
  }) {
    final normalizedEmail = ownerEmail.trim().toLowerCase();
    final user = getUser(normalizedEmail);
    final encryptedNote = isPrivate && user != null
        ? _securityService.encryptPrivateText(privateNote, user.passwordHash)
        : null;
    _recipes.add(
      Recipe(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        ownerEmail: normalizedEmail,
        title: title.trim(),
        ingredients: ingredients,
        steps: steps.trim(),
        mealType: mealType,
        minutes: minutes,
        isPrivate: isPrivate,
        encryptedNote: encryptedNote,
      ),
    );
  }

  void toggleFavorite(String recipeId) {
    final index = _recipes.indexWhere((recipe) => recipe.id == recipeId);
    if (index == -1) {
      return;
    }
    final recipe = _recipes[index];
    _recipes[index] = recipe.copyWith(isFavorite: !recipe.isFavorite);
  }

  String privateNoteFor(Recipe recipe, AppUser user) {
    if (!recipe.isPrivate || recipe.encryptedNote == null) {
      return '';
    }
    return _securityService.decryptPrivateText(
      recipe.encryptedNote!,
      user.passwordHash,
    );
  }
}
