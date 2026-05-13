
# Recipe Book Flutter App

An offline Flutter recipe book demo that includes user authentication, private recipes, ingredient search, favorites, validation, and a clean Material UI.

## Features

- Register and sign in with email/password validation.
- View recipes owned by the signed-in user.
- Add recipes with title, meal type, cooking time, ingredients, and steps.
- Mark recipes as favorites and filter the list to favorites only.
- Create private recipes with encrypted private notes.
- Search recipes by title or ingredient.

Demo account:

- Email: `chef@example.com`
- Password: `Recipe123`

## Security Notes

This project demonstrates the required security concepts without external packages:

- Passwords are never stored as plain text. They are salted and hashed before being kept by the repository.
- Private recipe notes are encrypted before they are stored.
- Forms validate email, password strength, required recipe fields, and cooking time.
- Recipes are scoped to the currently signed-in user, so private recipes do not appear across accounts.

For production, replace the in-memory repository with Firebase Auth, Firestore security rules, and `flutter_secure_storage` or a platform-backed keychain/keystore.

## Why Flutter

Flutter is appropriate for this recipe book because it can deliver the same codebase to Android, iOS, desktop, and web. The UI uses Material components, so forms, navigation, filters, and recipe cards stay consistent across screen sizes while keeping development fast for a student project.

## Run

```bash
flutter pub get
flutter run -d edge
```

## Test and Analyze

```bash
flutter analyze
flutter test
```

## Rubric Coverage

- Functionality: auth flow, add recipe, search, favorites, private recipe notes.
- Code quality: separated model, repository, security service, and UI.
- Security: hashing, encryption demo, validation, user-scoped data.
- UI/UX: Material design, intuitive navigation, responsive list/forms.
- Documentation: setup, demo login, security notes, and Flutter justification.
- Bonus: tests and offline functionality.
