import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_book/main.dart';

void main() {
  testWidgets('shows authentication screen', (tester) async {
    await tester.pumpWidget(const RecipeBookApp());

    expect(find.text('Recipe Book'), findsWidgets);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.byIcon(Icons.menu_book_rounded), findsOneWidget);
  });
}
