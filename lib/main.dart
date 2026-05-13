import 'package:flutter/material.dart';

import 'data/recipe_repository.dart';
import 'models/recipe.dart';
import 'security/security_service.dart';

void main() {
  runApp(const RecipeBookApp());
}

class RecipeBookApp extends StatefulWidget {
  const RecipeBookApp({super.key});

  @override
  State<RecipeBookApp> createState() => _RecipeBookAppState();
}

class _RecipeBookAppState extends State<RecipeBookApp> {
  final _securityService = SecurityService();
  late final RecipeRepository _repository = RecipeRepository(_securityService);
  AppUser? _currentUser;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0F766E),
      primary: const Color(0xFF0F766E),
      secondary: const Color(0xFFEAB308),
      tertiary: const Color(0xFFE11D48),
      surface: const Color(0xFFFFFBF5),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Recipe Book',
      theme: ThemeData(
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFFFFBF5),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFF17211F),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: Color(0xFFE8DED0)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE1D6C7)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE1D6C7)),
          ),
        ),
      ),
      home: _currentUser == null
          ? AuthScreen(
              securityService: _securityService,
              repository: _repository,
              onSignedIn: (user) => setState(() => _currentUser = user),
            )
          : RecipeHomeScreen(
              user: _currentUser!,
              repository: _repository,
              onSignOut: () => setState(() => _currentUser = null),
            ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    required this.securityService,
    required this.repository,
    required this.onSignedIn,
    super.key,
  });

  final SecurityService securityService;
  final RecipeRepository repository;
  final ValueChanged<AppUser> onSignedIn;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'chef@example.com');
  final _passwordController = TextEditingController(text: 'Recipe123');
  bool _isRegistering = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;
    final user = _isRegistering
        ? widget.repository.register(email: email, password: password)
        : widget.repository.signIn(email: email, password: password);
    if (user == null) {
      setState(() => _error = 'Invalid email or password.');
      return;
    }
    widget.onSignedIn(user);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 760;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE8DED0)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 28,
                          offset: Offset(0, 18),
                        ),
                      ],
                    ),
                    child: Flex(
                      direction: isWide ? Axis.horizontal : Axis.vertical,
                      children: [
                        Expanded(
                          flex: isWide ? 5 : 0,
                          child: const AuthBrandPanel(),
                        ),
                        Expanded(
                          flex: isWide ? 4 : 0,
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _isRegistering
                                        ? 'Create your kitchen account'
                                        : 'Welcome back',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFF17211F),
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Secure access for private recipes, favorites, and family notes.',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 24),
                                  TextFormField(
                                    controller: _emailController,
                                    decoration: const InputDecoration(
                                      labelText: 'Email',
                                      prefixIcon: Icon(Icons.alternate_email),
                                    ),
                                    keyboardType: TextInputType.emailAddress,
                                    validator: (value) => widget
                                        .securityService
                                        .validateEmail(value ?? ''),
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    decoration: InputDecoration(
                                      labelText: 'Password',
                                      prefixIcon:
                                          const Icon(Icons.lock_outline),
                                      suffixIcon: IconButton(
                                        tooltip: _obscurePassword
                                            ? 'Show password'
                                            : 'Hide password',
                                        onPressed: () => setState(
                                          () => _obscurePassword =
                                              !_obscurePassword,
                                        ),
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility
                                              : Icons.visibility_off,
                                        ),
                                      ),
                                    ),
                                    validator: (value) => widget
                                        .securityService
                                        .validatePassword(value ?? ''),
                                  ),
                                  if (_error != null) ...[
                                    const SizedBox(height: 12),
                                    ErrorBanner(message: _error!),
                                  ],
                                  const SizedBox(height: 20),
                                  FilledButton.icon(
                                    onPressed: _submit,
                                    icon: Icon(
                                      _isRegistering
                                          ? Icons.person_add_alt_1
                                          : Icons.login,
                                    ),
                                    label: Text(
                                      _isRegistering
                                          ? 'Create Account'
                                          : 'Sign In',
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () => setState(() {
                                      _error = null;
                                      _isRegistering = !_isRegistering;
                                    }),
                                    child: Text(
                                      _isRegistering
                                          ? 'Already have an account? Sign in'
                                          : 'Need an account? Register',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthBrandPanel extends StatelessWidget {
  const AuthBrandPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 360),
      decoration: const BoxDecoration(
        color: Color(0xFF12312D),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          bottomLeft: Radius.circular(8),
        ),
      ),
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAB308),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: Color(0xFF17211F),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Recipe Book',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Private recipes, organized like a real kitchen system.',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      height: 1.08,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                'Store family notes, search ingredients, and keep favorite dishes ready for the next meal plan.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFFE7F1EF),
                      height: 1.45,
                    ),
              ),
            ],
          ),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FeaturePill(icon: Icons.lock_outline, label: 'Encrypted notes'),
              FeaturePill(icon: Icons.favorite_border, label: 'Favorites'),
              FeaturePill(icon: Icons.search, label: 'Ingredient search'),
            ],
          ),
        ],
      ),
    );
  }
}

class FeaturePill extends StatelessWidget {
  const FeaturePill({
    required this.icon,
    required this.label,
    super.key,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: const Color(0xFFFACC15)),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}

class RecipeHomeScreen extends StatefulWidget {
  const RecipeHomeScreen({
    required this.user,
    required this.repository,
    required this.onSignOut,
    super.key,
  });

  final AppUser user;
  final RecipeRepository repository;
  final VoidCallback onSignOut;

  @override
  State<RecipeHomeScreen> createState() => _RecipeHomeScreenState();
}

class _RecipeHomeScreenState extends State<RecipeHomeScreen> {
  final _searchController = TextEditingController();
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Recipe> get _allRecipes => widget.repository.recipesFor(
        widget.user.email,
      );

  List<Recipe> get _visibleRecipes {
    final query = _searchController.text.trim().toLowerCase();
    return _allRecipes.where((recipe) {
      final matchesFavorite = !_favoritesOnly || recipe.isFavorite;
      final matchesSearch = query.isEmpty ||
          recipe.title.toLowerCase().contains(query) ||
          recipe.ingredients.any(
            (ingredient) => ingredient.toLowerCase().contains(query),
          );
      return matchesFavorite && matchesSearch;
    }).toList();
  }

  void _openAddRecipe() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AddRecipeScreen(
          user: widget.user,
          repository: widget.repository,
        ),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final recipes = _visibleRecipes;
    final favoriteCount = _allRecipes.where((recipe) => recipe.isFavorite).length;
    final privateCount = _allRecipes.where((recipe) => recipe.isPrivate).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Book'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton.filledTonal(
              tooltip: 'Sign out',
              onPressed: widget.onSignOut,
              icon: const Icon(Icons.logout),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddRecipe,
        icon: const Icon(Icons.add),
        label: const Text('Recipe'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 96),
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DashboardHeader(
                  email: widget.user.email,
                  total: _allRecipes.length,
                  favorites: favoriteCount,
                  privateRecipes: privateCount,
                ),
                const SizedBox(height: 18),
                RecipeToolbar(
                  controller: _searchController,
                  favoritesOnly: _favoritesOnly,
                  onSearchChanged: (_) => setState(() {}),
                  onFilterChanged: (value) => setState(
                    () => _favoritesOnly = value,
                  ),
                ),
                const SizedBox(height: 18),
                if (recipes.isEmpty)
                  const EmptyState()
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final columns = width >= 980
                          ? 3
                          : width >= 660
                              ? 2
                              : 1;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: columns == 1 ? 1.42 : 0.98,
                        ),
                        itemCount: recipes.length,
                        itemBuilder: (context, index) {
                          final recipe = recipes[index];
                          return RecipeCard(
                            recipe: recipe,
                            privateNote: widget.repository.privateNoteFor(
                              recipe,
                              widget.user,
                            ),
                            onFavorite: () {
                              widget.repository.toggleFavorite(recipe.id);
                              setState(() {});
                            },
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    required this.email,
    required this.total,
    required this.favorites,
    required this.privateRecipes,
    super.key,
  });

  final String email;
  final int total;
  final int favorites;
  final int privateRecipes;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF12312D),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kitchen Workspace',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              email,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFE7F1EF),
                  ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                StatTile(
                  icon: Icons.restaurant_menu,
                  label: 'Recipes',
                  value: total.toString(),
                  color: const Color(0xFFFACC15),
                ),
                StatTile(
                  icon: Icons.favorite,
                  label: 'Favorites',
                  value: favorites.toString(),
                  color: const Color(0xFFFB7185),
                ),
                StatTile(
                  icon: Icons.lock,
                  label: 'Private',
                  value: privateRecipes.toString(),
                  color: const Color(0xFF5EEAD4),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 154,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              Text(
                label,
                style: const TextStyle(color: Color(0xFFE7F1EF)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class RecipeToolbar extends StatelessWidget {
  const RecipeToolbar({
    required this.controller,
    required this.favoritesOnly,
    required this.onSearchChanged,
    required this.onFilterChanged,
    super.key,
  });

  final TextEditingController controller;
  final bool favoritesOnly;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<bool> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        final search = TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Search recipes or ingredients',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: onSearchChanged,
        );
        final filters = SegmentedButton<bool>(
          segments: const [
            ButtonSegment(
              value: false,
              icon: Icon(Icons.restaurant_menu),
              label: Text('All'),
            ),
            ButtonSegment(
              value: true,
              icon: Icon(Icons.favorite),
              label: Text('Favorites'),
            ),
          ],
          selected: {favoritesOnly},
          onSelectionChanged: (selection) => onFilterChanged(selection.first),
        );
        if (isWide) {
          return Row(
            children: [
              Expanded(child: search),
              const SizedBox(width: 12),
              filters,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            search,
            const SizedBox(height: 12),
            filters,
          ],
        );
      },
    );
  }
}

class RecipeCard extends StatelessWidget {
  const RecipeCard({
    required this.recipe,
    required this.privateNote,
    required this.onFavorite,
    super.key,
  });

  final Recipe recipe;
  final String privateNote;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 72,
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _mealColor(recipe.mealType),
            ),
            child: Row(
              children: [
                Icon(
                  _mealIcon(recipe.mealType),
                  color: Colors.white,
                  size: 30,
                ),
                const Spacer(),
                IconButton.filled(
                  tooltip: recipe.isFavorite
                      ? 'Remove from favorites'
                      : 'Add to favorites',
                  onPressed: onFavorite,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: recipe.isFavorite
                        ? const Color(0xFFE11D48)
                        : const Color(0xFF334155),
                  ),
                  icon: Icon(
                    recipe.isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF17211F),
                        ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      CompactChip(
                        icon: Icons.timer_outlined,
                        label: '${recipe.minutes} min',
                      ),
                      CompactChip(
                        icon: Icons.category_outlined,
                        label: recipe.mealType.name,
                      ),
                      if (recipe.isPrivate)
                        const CompactChip(
                          icon: Icons.lock_outline,
                          label: 'private',
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    recipe.ingredients.join(', '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF475569),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Text(
                      recipe.steps,
                      maxLines: privateNote.isEmpty ? 4 : 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (privateNote.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFFED7AA)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.enhanced_encryption_outlined,
                              size: 18,
                              color: Color(0xFFC2410C),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                privateNote,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _mealColor(MealType mealType) {
    return switch (mealType) {
      MealType.breakfast => const Color(0xFFD97706),
      MealType.lunch => const Color(0xFF0F766E),
      MealType.dinner => const Color(0xFF7C3AED),
      MealType.dessert => const Color(0xFFE11D48),
      MealType.snack => const Color(0xFF2563EB),
    };
  }

  IconData _mealIcon(MealType mealType) {
    return switch (mealType) {
      MealType.breakfast => Icons.wb_sunny_outlined,
      MealType.lunch => Icons.lunch_dining,
      MealType.dinner => Icons.dinner_dining,
      MealType.dessert => Icons.icecream_outlined,
      MealType.snack => Icons.bakery_dining_outlined,
    };
  }
}

class CompactChip extends StatelessWidget {
  const CompactChip({
    required this.icon,
    required this.label,
    super.key,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: const Color(0xFF0F766E)),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE8DED0)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 52, horizontal: 20),
        child: Column(
          children: [
            Icon(
              Icons.no_food_outlined,
              color: Theme.of(context).colorScheme.primary,
              size: 52,
            ),
            const SizedBox(height: 12),
            Text(
              'No recipes found',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            const Text('Try a different search or add a new recipe.'),
          ],
        ),
      ),
    );
  }
}

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({
    required this.user,
    required this.repository,
    super.key,
  });

  final AppUser user;
  final RecipeRepository repository;

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();
  final _minutesController = TextEditingController(text: '30');
  final _privateNoteController = TextEditingController();
  MealType _mealType = MealType.lunch;
  bool _isPrivate = false;

  @override
  void dispose() {
    _titleController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    _minutesController.dispose();
    _privateNoteController.dispose();
    super.dispose();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required.';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final ingredients = _ingredientsController.text
        .split(',')
        .map((ingredient) => ingredient.trim())
        .where((ingredient) => ingredient.isNotEmpty)
        .toList();
    widget.repository.addRecipe(
      ownerEmail: widget.user.email,
      title: _titleController.text,
      ingredients: ingredients,
      steps: _stepsController.text,
      mealType: _mealType,
      minutes: int.parse(_minutesController.text),
      isPrivate: _isPrivate,
      privateNote: _privateNoteController.text,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Recipe')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
              children: [
                Text(
                  'Recipe details',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Keep instructions clear and add private notes for sensitive family details.',
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Recipe title',
                    prefixIcon: Icon(Icons.edit_note),
                  ),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 560;
                    final mealType = DropdownButtonFormField<MealType>(
                      initialValue: _mealType,
                      decoration: const InputDecoration(
                        labelText: 'Meal type',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: MealType.values
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(type.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _mealType = value!),
                    );
                    final minutes = TextFormField(
                      controller: _minutesController,
                      decoration: const InputDecoration(
                        labelText: 'Cooking time',
                        suffixText: 'minutes',
                        prefixIcon: Icon(Icons.timer_outlined),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final parsedMinutes = int.tryParse(value ?? '');
                        if (parsedMinutes == null || parsedMinutes <= 0) {
                          return 'Enter a valid cooking time.';
                        }
                        return null;
                      },
                    );
                    if (!isWide) {
                      return Column(
                        children: [
                          mealType,
                          const SizedBox(height: 12),
                          minutes,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: mealType),
                        const SizedBox(width: 12),
                        Expanded(child: minutes),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ingredientsController,
                  decoration: const InputDecoration(
                    labelText: 'Ingredients',
                    hintText: 'Separate ingredients with commas',
                    prefixIcon: Icon(Icons.local_dining),
                  ),
                  minLines: 2,
                  maxLines: 4,
                  validator: _required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _stepsController,
                  decoration: const InputDecoration(
                    labelText: 'Cooking steps',
                    prefixIcon: Icon(Icons.format_list_numbered),
                  ),
                  minLines: 4,
                  maxLines: 7,
                  validator: _required,
                ),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE8DED0)),
                  ),
                  child: SwitchListTile(
                    secondary: const Icon(Icons.lock_outline),
                    title: const Text('Private recipe'),
                    subtitle:
                        const Text('Private notes are encrypted in storage.'),
                    value: _isPrivate,
                    onChanged: (value) => setState(() => _isPrivate = value),
                  ),
                ),
                if (_isPrivate) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _privateNoteController,
                    decoration: const InputDecoration(
                      labelText: 'Encrypted private note',
                      prefixIcon: Icon(Icons.enhanced_encryption_outlined),
                    ),
                    minLines: 2,
                    maxLines: 4,
                    validator: _required,
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Recipe'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
