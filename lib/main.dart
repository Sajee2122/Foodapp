import 'package:material_ui/material_ui.dart';

import 'view_models/recipe_view_model.dart';
import 'views/recipe_details_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF166534);
    const paleGreen = Color(0xFFDCFCE7);

    return MaterialApp(
      title: 'Food & Nutrition',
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
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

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
    final recipe = const RecipeViewModel().sampleRecipe;
    final pages = [
      TabCard(
        icon: Icons.restaurant_menu,
        title: 'Explore recipes',
        description: '${recipe.name} · ${recipe.prepMinutes} min prep',
        action: FilledButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => RecipeDetailsScreen(recipe: recipe),
              ),
            );
          },
          child: const Text('View recipe'),
        ),
      ),
      TabCard(
        icon: Icons.bookmark_outline,
        title: 'No saved recipes yet',
        description: 'Your bookmarked recipes will appear here.',
        action: FilledButton(
          onPressed: () => selectTab(0),
          child: const Text('Back to Explore'),
        ),
      ),
      const TabCard(
        icon: Icons.person_outline,
        title: 'Your account',
        description: 'Sign-in will be available here when accounts are set up.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(tabTitles[selectedTab])),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [pages[selectedTab]],
        ),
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
