import 'package:material_ui/material_ui.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'models/recipe.dart';
import 'repositories/recipe_repository.dart';
import 'view_models/recipe_view_model.dart';
import 'view_models/account_view_model.dart';
import 'views/account_screen.dart';
import 'views/explore_screen.dart';
import 'views/downloads_screen.dart';
import 'views/favorite_notes_screen.dart';
import 'views/favorites_section.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: androidFirebaseOptions);
  runApp(
    MyApp(
      loadRecipes: RecipeRepository().loadRecipes,
      account: AccountViewModel(FirebaseAuth.instance),
    ),
  );
}

Future<List<Recipe>> loadSampleRecipes() async {
  return [const RecipeViewModel().sampleRecipe];
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.loadRecipes = loadSampleRecipes, this.account});

  final Future<List<Recipe>> Function() loadRecipes;
  final AccountViewModel? account;

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF166534);
    const paleGreen = Color(0xFFDCFCE7);

    return MaterialApp(
      title: 'SimplyFood',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: darkGreen).copyWith(
          primary: darkGreen,
          onPrimary: Colors.white,
          surface: Colors.white,
          secondaryContainer: paleGreen,
          onSecondaryContainer: darkGreen,
        ),
        scaffoldBackgroundColor: Colors.white,
        cardTheme: const CardThemeData(color: paleGreen, elevation: 0),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: paleGreen,
        ),
      ),
      home: account == null
          ? HomeScreen(loadRecipes: loadRecipes)
          : WelcomeGate(account: account!, loadRecipes: loadRecipes),
    );
  }
}

class WelcomeGate extends StatefulWidget {
  const WelcomeGate({
    super.key,
    required this.account,
    required this.loadRecipes,
  });

  final AccountViewModel account;
  final Future<List<Recipe>> Function() loadRecipes;

  @override
  State<WelcomeGate> createState() => _WelcomeGateState();
}

class _WelcomeGateState extends State<WelcomeGate> {
  late final signInChanges = widget.account.changes;
  bool continueAsGuest = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: signInChanges,
      initialData: widget.account.user,
      builder: (context, snapshot) {
        if (snapshot.data != null || continueAsGuest) {
          return HomeScreen(
            account: widget.account,
            loadRecipes: widget.loadRecipes,
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('SimplyFood')),
          body: SafeArea(
            child: AccountScreen(
              account: widget.account,
              onContinueAsGuest: () => setState(() => continueAsGuest = true),
            ),
          ),
        );
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.loadRecipes, this.account});

  final Future<List<Recipe>> Function() loadRecipes;
  final AccountViewModel? account;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedTab = 0;

  void selectTab(int index) {
    setState(() {
      selectedTab = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    const tabTitles = ['Explore', 'Saved', 'Account'];
    final userId = widget.account?.user?.uid;
    final pages = [
      ExploreScreen(loadRecipes: widget.loadRecipes, userId: userId),
      if (userId != null)
        FavoritesSection(key: ValueKey(userId), userId: userId)
      else
        TabCard(
          icon: Icons.bookmark_outline,
          title: 'No saved recipes yet',
          description: 'Sign in from Account to bookmark recipes.',
          action: FilledButton(
            onPressed: () => selectTab(0),
            child: const Text('Back to Explore'),
          ),
        ),
      if (widget.account case final account?)
        AccountScreen(account: account)
      else
        const Center(child: Text('Your account')),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(tabTitles[selectedTab])),
      body: SafeArea(
        bottom: false,
        child: selectedTab == 1
            ? ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  pages[selectedTab],
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.download),
                    label: const Text('Downloads'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const DownloadsScreen(),
                      ),
                    ),
                  ),
                  if (userId != null)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.edit_note),
                      label: const Text('Favorite Notes'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => FavoriteNotesScreen(userId: userId),
                        ),
                      ),
                    ),
                ],
              )
            : pages[selectedTab],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: selectTab,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Explore'),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}

class TabCard extends StatelessWidget {
  const TabCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.action,
  });

  final IconData icon;
  final String title;
  final String description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 32),
            const SizedBox(height: 12),
            Text(title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(description),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
