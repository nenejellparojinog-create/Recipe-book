enum MealType {
  breakfast,
  lunch,
  dinner,
  dessert,
  snack,
}

class Recipe {
  const Recipe({
    required this.id,
    required this.ownerEmail,
    required this.title,
    required this.ingredients,
    required this.steps,
    required this.mealType,
    required this.minutes,
    required this.isPrivate,
    this.isFavorite = false,
    this.encryptedNote,
  });

  final String id;
  final String ownerEmail;
  final String title;
  final List<String> ingredients;
  final String steps;
  final MealType mealType;
  final int minutes;
  final bool isPrivate;
  final bool isFavorite;
  final String? encryptedNote;

  Recipe copyWith({
    String? id,
    String? ownerEmail,
    String? title,
    List<String>? ingredients,
    String? steps,
    MealType? mealType,
    int? minutes,
    bool? isPrivate,
    bool? isFavorite,
    String? encryptedNote,
  }) {
    return Recipe(
      id: id ?? this.id,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      title: title ?? this.title,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      mealType: mealType ?? this.mealType,
      minutes: minutes ?? this.minutes,
      isPrivate: isPrivate ?? this.isPrivate,
      isFavorite: isFavorite ?? this.isFavorite,
      encryptedNote: encryptedNote ?? this.encryptedNote,
    );
  }
}
